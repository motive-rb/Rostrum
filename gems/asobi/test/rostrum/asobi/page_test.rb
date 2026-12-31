# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"
require "test_helper"

class PageTest < Minitest::Test
  PAGE = Rostrum::Asobi.const_get(:Page).html

  # Stands in for a browser and for asobi's check and painter: the painter's
  # photos are those of PHOTOS, each of which comes, or fails, after the script
  # has asked for it, and DRAWN keeps how wide each photo's copies were when the
  # picture was drawn.
  STAND_IN = <<~JS
    class HTMLCanvasElement { getContext(kind, how) { return { kind, ...how }; } }
    const page = new HTMLCanvasElement(), DRAWN = [];
    Object.assign(globalThis, { innerWidth: 4, innerHeight: 2, HTMLCanvasElement, document: { querySelector: () => page } });
    const come = ({ width, height, copies }) => {
      const photo = Object.assign(new EventTarget(), { width, height, c: [] });
      setTimeout(() => { photo.c.push(...copies || []); photo.dispatchEvent(new Event(copies ? "load" : "error")); });
      return photo;
    };
    globalThis.AsobiCheck = { reel: (reel) => reel };
    globalThis.AsobiPaint = { prepare: (reel) => ({ photos: PHOTOS.map(come), draw(context) { DRAWN.push([context.willReadFrequently, this.photos.map((photo) => photo.c.map((copy) => copy.width))]); } }) };
  JS

  def test_the_page_brings_asobis_check_and_painter = %w[AsobiCheck AsobiPaint].each { assert_match(/\.#{it} = /, PAGE) }

  def test_the_page_is_kept_in_the_folder_its_given = Dir.mktmpdir("rostrum-asobi-") { assert_equal PAGE, File.read(Rostrum::Asobi.const_get(:Page).kept_in(it)) }

  def test_a_picture_is_drawn_once_its_photos_have_come = assert_equal [[], [[true, [[8, 4]]]]], draw({ width: 8, height: 8, copies: [{ width: 8, height: 8 }, { width: 4, height: 4 }] })

  def test_a_photo_longer_than_asobis_copies_is_drawn_from_itself
    wide, tall = [[4096, 1], [1, 4096]].map { |width, height| { width:, height:, copies: [{ width: (width / 2.0).ceil, height: (height / 2.0).ceil }] } }

    assert_equal [[], [[true, [[4096, 2048], [1, 1]]]]], draw(wide, tall)
  end

  def test_the_photos_that_chrome_cant_read_are_told = assert_equal ["b"], draw({ width: 1, height: 1, copies: [{ width: 1, height: 1 }] }, { width: 0, height: 0 }).first

  # The player measures words at 999 pixels, at which a font such as system-ui is
  # narrower, and again at their size.
  def test_words_are_as_wide_as_they_are_at_their_size
    words = [99.9, 3.5, "center", "10px Menlo", 80, 9, 2, [0, 0, 0, 0], 6.5, 86.5]
    page = "globalThis.AsobiPaint = { prepare: () => ({ words: [#{JSON.generate(words)}], draw() {} }) }; HTMLCanvasElement.prototype.getContext = () => ({ measureText: () => ({ actualBoundingBoxAscent: 7 }) });"

    assert_equal({ "width" => 86.5, "ascent" => 9, "descent" => 2, "cap_height" => 7 }, told(page, "Promise.resolve(measure({}))"))
  end

  # What the page tells of drawing a reel with +photos+, and what it had drawn.
  private def draw(*photos)
    reel = { images: photos.zip("a".."z").map { |_, src| { src: } } }
    told("const PHOTOS = #{JSON.generate(photos)};", "draw(#{JSON.generate(reel)}).then((told) => [told, DRAWN])")
  end

  # What +asked+ comes to on the page, whose stand-ins +setting+ adds to.
  private def told(setting, asked)
    script = "#{STAND_IN}\n#{setting}\n#{Rostrum::Asobi.const_get(:Page)::SCRIPT}\n#{asked}.then((told) => console.log(JSON.stringify(told)))"
    JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
  end
end
