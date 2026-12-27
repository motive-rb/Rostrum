# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "zlib"
require "test_helper"

# Images made from raw pixels.
class PixelsTest < Minitest::Test
  include Rostrum

  # Two pixels across and three down, each byte different from its neighbors.
  RGBA = (0...24).map { it * 10 }.pack("C*").freeze

  def test_an_image_holds_its_pixels_as_they_are = assert_equal RGBA, rows(image.png)

  def test_its_file_is_a_png_of_8_bit_rgba_in_srgb
    header, srgb, = chunks(image.png)

    assert_equal [["IHDR", [2, 3, 8, 6, 0, 0, 0]], ["sRGB", "\0"]], [[header.first, header.last.unpack("NNC5")], srgb]
  end

  def test_each_chunk_of_the_file_is_followed_by_its_checksum
    png = image.png
    ends = chunks(png).sum(8) { |_, data| data.bytesize + 12 }

    assert_equal png.bytesize, ends
    assert_includes png, ["IEND", Zlib.crc32("IEND")].pack("a4N")
  end

  def test_it_is_drawn_at_its_own_size_unless_told = assert_equal [5.0, 6.0, 2.0, 3.0], image.to_h.values_at(:x, :y, :width, :height)

  def test_it_can_be_drawn_at_any_size = assert_equal [512.0, 256.0], Image.of(2, 3, RGBA, x: 0.0, y: 0.0, width: 512.0, height: 256.0).to_h.values_at(:width, :height)

  def test_what_answers_a_width_a_height_and_bytes_is_taken_whole
    assert_equal image, Image.of(Frame.new(2, 3, :rgba, RGBA), x: 5.0, y: 6.0)
    assert_equal image, Image.of(Data.define(:width, :height, :bytes).new(2.0, 3, RGBA), x: 5.0, y: 6.0)
  end

  def test_images_of_the_same_pixels_are_one_image = assert_equal 1, [image, Image.of(2, 3, RGBA.dup, x: 5, y: 6)].uniq.size

  def test_an_image_keeps_its_pixels_when_the_bytes_change
    bytes = RGBA.dup
    made = Image.of(2, 3, bytes, x: 5.0, y: 6.0)
    bytes.clear

    assert_equal image, made
  end

  def test_bytes_of_any_encoding_count_as_bytes = assert_equal "\xC3\xA9\xC3\xA9".b, rows(Image.of(1, 1, "\u00E9\u00E9", x: 0.0, y: 0.0).png)

  def test_bytes_that_dont_add_up_are_refused_with_how_many_there_should_be = assert_refused("2 by 3 pixels are 24 bytes, and these are 23") { Image.of(2, 3, RGBA.byteslice(1..), x: 0.0, y: 0.0) }

  def test_a_side_that_is_no_whole_number_above_0_is_refused = { 0 => "0", -1 => "-1", 1.5 => "1.5", nil => "nil", "2" => "a String" }.each { |side, found| assert_refused("An image's width in pixels takes a whole number above 0, not #{found}") { Image.of(side, 3, RGBA, x: 0.0, y: 0.0) } }

  def test_bytes_that_are_no_string_are_refused = assert_refused("An image's bytes in pixels takes a String, not an Array") { Image.of(2, 3, RGBA.bytes, x: 0.0, y: 0.0) }

  def test_what_lacks_one_of_the_three_is_refused_by_its_name = assert_refused("a width, a height, and bytes, and", "lacks bytes") { Image.of(Data.define(:width, :height).new(1, 1), x: 0.0, y: 0.0) }

  def test_a_frame_handed_over_as_a_picture_is_told_the_way = assert_refused("Rostrum::Image.of from pixels") { Group.new(pictures: [Frame.new(1, 1, :rgba, "\0\0\0\0".b)]) }

  private def image = Image.of(2, 3, RGBA, x: 5.0, y: 6.0)

  private def chunks(png)
    rest = png.byteslice(8..)
    found = []
    until rest.empty?
      length = rest.unpack1("N")
      found << [rest.byteslice(4, 4), rest.byteslice(8, length)]
      rest = rest.byteslice((length + 12)..)
    end
    found
  end

  # The pixels of a PNG, each row of which starts with a byte that says it
  # isn't filtered.
  private def rows(png)
    stride = (chunks(png).first.last.unpack1("N") * 4) + 1
    Zlib::Inflate.inflate(chunks(png).find { it.first == "IDAT" }.last).bytes.each_slice(stride).flat_map { it.drop(1) }.pack("C*")
  end

  private def assert_refused(*said, &)
    message = assert_raises(ArgumentError, &).message
    said.each { assert_includes message, it }
  end
end
