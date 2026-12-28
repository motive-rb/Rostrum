# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class EqualityTest < Minitest::Test
  include Rostrum

  # Each value a picture is made of, with every number made by +number+.
  def self.values(number)
    none, one = number.call(0), number.call(1)
    color = Color.new(red: none, green: one, blue: none, alpha: one)
    font = Font.new(family: "Menlo", size: one, weight: one, spacing: none)
    rect = Rect.new(none, none, one, one)
    matrix = Matrix.new(one, none, none, one, none, one)
    shadow = Shadow.new(color:, right: one, down: none, blur: one, opacity: one)
    look = Look.new(fill: color, stroke: :none, stroke_width: one, opacity: one, effects: [shadow, Clip.new(rect)], blend: :multiply)
    path = Path.new(commands: [[:move, none, none], [:line, one, none], [:cubic, none, one, one, none, one, one], [:close]])
    words = Words.new(text: "$", font:, x: none, y: one)
    image = Image.new(png: "png", x: none, y: none, width: one, height: one)
    placed = Placed.new(matrix, rect)
    styled = Styled.new(look, words)
    [color, font, rect, matrix, shadow, look, path, words, image, placed, styled, Group.new(pictures: [placed, styled, path, image], look:)]
  end

  def test_whole_and_floating_numbers_make_one_value = assert_one(EqualityTest.values(:to_i.to_proc), EqualityTest.values(:to_f.to_proc))

  def test_rationals_and_negative_zeros_make_one_value_with_floats = assert_one(EqualityTest.values(:to_r.to_proc), EqualityTest.values(-> (number) { number.zero? ? -0.0 : number.to_f }))

  def test_whole_counts_read_back_whole
    color = Color.new(red: 18.0, green: 16r, blue: 13)

    assert_equal "18 16 13 700", [color.red, color.green, color.blue, Font.new(family: "Menlo", size: 1, weight: 700.0).weight].join(" ")
  end

  def test_a_fraction_of_a_count_is_kept_as_a_float = assert_one([Color.new(red: 127.5, green: 0, blue: 0)], [Color.new(red: 255r / 2, green: 0, blue: 0)])

  def test_an_images_bytes_are_one_value_however_they_are_tagged = assert_one([Image.new(png: "\x89PNG", x: 0, y: 0, width: 1, height: 1)], [Image.new(png: "\x89PNG".b, x: 0, y: 0, width: 1, height: 1)])

  private def assert_one(left, right)
    assert_equal left, right
    assert_equal left.size, (left + right).uniq.size
  end
end

class UnchangingPictureTest < Minitest::Test
  include Rostrum

  def test_what_a_picture_was_made_from_can_change_without_it
    command, text, family, png = [:move, 0.0, 0.0], +"$", +"Menlo", +"png"
    commands, pictures, effects = [command], [], []
    picture = Group.new(pictures:, look: Look.new(effects:))
    pictures << Path.new(commands:) << Words.new(text:, font: Font.new(family:, size: 1.0), x: 0.0, y: 0.0) << Image.new(png:, x: 0.0, y: 0.0, width: 1.0, height: 1.0)
    group = Group.new(pictures:)
    before = Marshal.dump([picture, group])
    command << 1.0
    commands << [:close]
    pictures.clear
    effects << Clip.new(group)
    [text, family, png].each { it << "!" }

    assert_equal before, Marshal.dump([picture, group])
  end

  def test_nothing_a_picture_is_made_of_can_be_changed = assert_empty(changeable(group))

  def test_a_copy_of_a_picture_cannot_be_changed_either
    copy = Marshal.load(Marshal.dump(group))

    assert_equal [group, []], [copy, changeable(copy)]
  end

  private def group
    font = Font.new(family: +"Menlo", size: 1.0)
    words = Words.new(text: +"$", font:, x: 0.0, y: 0.0)
    path = Path.new(commands: [[:move, 0.0, 0.0]])
    image = Image.new(png: +"png", x: 0.0, y: 0.0, width: 1.0, height: 1.0)
    Group.new(pictures: [path, words, image], look: Look.new(effects: [Clip.new(path)]))
  end

  private def changeable(value)
    parts = case value
    when Data then value.to_h.values
    when Array then value
    else []
    end
    [*([value] unless value.frozen?), *parts.flat_map { changeable(it) }]
  end
end
