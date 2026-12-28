# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "test_helper"

# Rostrum's images as asobi's photos, and back.
class ImageTest < Minitest::Test
  include Rostrum

  Reader = Rostrum::Asobi::Reader
  Writer = Rostrum::Asobi::Writer

  # Red::PNG where asobi's image puts it, 100 wide around the origin.
  PHOTO = Image.new(png: Red::PNG, x: -50.0, y: -25.0, width: 100.0, height: 50.0)
  FRAME = Rect.new(-50.0, -25.0, 100.0, 50.0)

  def test_an_image_goes_to_asobi_in_its_own_colors_whatever_is_around_it
    lined = Styled.new(Look.new(fill: Color::BLACK, stroke: Color::BLACK, stroke_width: 4.0), PHOTO)

    assert_equal [[["image", 0, 100, 50]], [{ "own" => true }]], reel(lined).values_at("shapes", "looks")
  end

  def test_a_reel_holds_an_image_once_however_often_it_is_drawn = assert_equal 1, reel(Group.new(pictures: [PHOTO, Placed.new(Matrix.translation(5.0, 0.0), PHOTO)])).fetch("images").size

  def test_an_image_is_inside_the_page_and_the_drawing_that_asobi_saves
    art = Writer.art(PHOTO)

    [::Asobi::Reel.html(art), art.to_svg].each { assert_includes it, "data:image/png;base64,#{[Red::PNG].pack('m0')}" }
  end

  # asobi shows 16 photos in a picture, and 40 MB of them.
  def test_a_picture_has_as_many_images_as_it_likes = assert_equal "ok", check(reel(Group.new(pictures: dots(17))))

  def test_asobis_photos_are_still_counted
    files = Array.new(17) { ::Asobi::ImageFile.read(Dots.png(it), name: "#{it}.png") }

    assert_match(/16 different photos/, assert_raises(ArgumentError) { ::Asobi::ImageFile.check_together(files) }.message)
  end

  def test_a_photo_comes_back_as_an_image = assert_equal PHOTO, Reader.picture(image(Red::PATH))

  def test_an_image_comes_back_from_asobi_as_it_was = assert_equal PHOTO, Reader.picture(Writer.art(PHOTO))

  def test_a_faded_photo_comes_back_faded = assert_equal Styled.new(Look.new(opacity: 0.5), PHOTO), Reader.picture(image(Red::PATH).opacity(0.5))

  def test_a_painted_photo_comes_back_as_its_shape_in_that_paint
    shape = Styled.new(Look.new(stroke: :none, effects: [Clip.new(PHOTO)]), FRAME)

    assert_equal Styled.new(Look.new(fill: Color.new(255, 0, 0, 1.0)), shape), Reader.picture(image(Red::PATH).colored("#ff0000"))
  end

  def test_a_line_around_a_photo_comes_back_as_its_frames
    lined = [image(Red::PATH)].to_art.stroke("#ff0000", width: 3)

    assert_equal [Group.new(pictures: [PHOTO, Styled.new(Look.new(fill: :none), FRAME)])], Reader.picture(lined).pictures
    assert_equal Color.new(255, 0, 0, 1.0), Reader.picture(lined).look.stroke
  end

  def test_a_photo_that_is_no_png_is_refused_by_name
    drawing = File.join(File.dirname(Red::PATH), "logo.svg").tap { File.write(it, '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 4 2"><rect width="4" height="2"/></svg>') }

    assert_equal "Rostrum's pictures can't hold logo.svg, which isn't a PNG file, which asobi drew", assert_raises(Rostrum::Asobi::Unsupported) { Reader.picture(image(drawing)) }.message
  end

  # Images of one pixel each, no two alike.
  private def dots(count) = Array.new(count) { Image.new(png: Dots.png(it), x: it.to_f, y: 0.0, width: 1.0, height: 1.0) }

  private def reel(picture) = ::Asobi::Reel.of(Writer.art(picture))

  private def check(reel)
    js = ::Asobi::Reel.inline_js(::Asobi::Reel::PAINTER.first)
    run = "try { module.exports.reel(#{JSON.generate(reel)}); console.log('ok') } catch (e) { console.log(e.message) }"
    Open3.capture2("node", "-", stdin_data: "#{js}\n#{run}").first.strip
  end
end
