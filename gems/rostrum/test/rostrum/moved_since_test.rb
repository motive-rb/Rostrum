# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# How far the farthest-moving mark went between two pictures.
class MovedSinceTest < Minitest::Test
  include Rostrum

  RED = Color.new(255, 0, 0)
  SQUARE = Rect.new(10.0, 20.0, 10.0, 10.0)
  NOTHING = Group.new(pictures: [])
  FONT = Font.new(family: "Menlo", size: 20.0)
  IMAGE = Image.new(png: "png", x: 0, y: 0, width: 10, height: 10)
  LINE = Path.new(commands: [[:move, 0, 0], [:line, 10, 0]])

  # Quarters of a circle 100 pixels in radius, around the frame's corner.
  CIRCLE = Path.new(commands: [[:move, 100, 0], [:cubic, 100, 55.22847498, 55.22847498, 100, 0, 100], [:cubic, -55.22847498, 100, -100, 55.22847498, -100, 0], [:cubic, -100, -55.22847498, -55.22847498, -100, 0, -100], [:cubic, 55.22847498, -100, 100, -55.22847498, 100, 0], [:close]])

  # A ruler whose letters are as wide as they are tall.
  RULER = Data.define do
    def width(text, font) = text.size * font.size
    def metrics(font) = Rostrum::Metrics.new(ascent: font.size, descent: 0.0, cap_height: font.size)
  end.new

  def test_a_mark_that_slid_moved_as_far_as_it_slid = assert_moved 5, slid(3, 4), SQUARE

  def test_it_is_as_far_either_way = assert_moved 5, SQUARE, slid(3, 4)

  def test_the_farthest_moving_mark_counts = assert_moved 7, both(SQUARE, slid(0, 7)), both(slid(2, 0), SQUARE)

  def test_what_stays_didnt_move = [SQUARE, CIRCLE, IMAGE, NOTHING].each { assert_moved 0, it, it }

  def test_a_turn_moves_the_corners_that_are_farthest_from_its_middle = assert_moved 10 * Math.sqrt(2), Placed.new(Matrix.rotation(180, about: SQUARE.middle), SQUARE), SQUARE

  def test_a_curve_moves_as_far_as_it_goes_and_not_as_far_as_its_control_points = assert_moved 200 * Math.sin(Math::PI / 8), Placed.new(Matrix.rotation(45), CIRCLE), CIRCLE, 0.03

  def test_a_curve_that_bends_moves_as_far_as_the_curve_does = assert_moved 4, bent(9), bent(0)

  def test_a_mark_that_grew_moved_as_far_as_its_farthest_corner = assert_moved 5, Rect.new(10, 20, 13, 14), SQUARE

  def test_how_a_mark_was_put_there_doesnt_matter = assert_moved 0, Group.new(pictures: [Placed.new(Matrix.translation(10, 20), Styled.new(Look.new, Rect.new(0, 0, 10, 10)))]), SQUARE

  def test_a_change_of_look_isnt_a_move
    looks = [Look.new(fill: RED, stroke: RED, stroke_width: 9), Look.new(opacity: 0.1, effects: [Shadow.new(color: RED, right: 50), Clip.new(Rect.new(0, 0, 15, 90))], blend: :add)]

    looks.each { |look| assert_moved 0, Styled.new(look, SQUARE), SQUARE }
  end

  {
    "more_marks" => [[SQUARE, SQUARE], [SQUARE]],
    "a_mark_of_another_kind" => [[SQUARE], [Path.new(commands: [[:move, 10, 20], [:line, 20, 20], [:line, 20, 30], [:line, 10, 30], [:close]])]],
    "marks_in_another_order" => [[SQUARE, IMAGE], [IMAGE, SQUARE]],
    "a_path_with_another_step" => [[LINE], [Path.new(commands: [*LINE.commands, [:close]])]],
    "other_words" => [[Words.new(text: "1", font: FONT, x: 0, y: 0)], [Words.new(text: "2", font: FONT, x: 0, y: 0)]],
    "another_image" => [[IMAGE], [IMAGE.with(png: "gif")]],
  }.each { |name, pictures| define_method(:"test_with_#{name}_nothing_says_what_moved_where") { assert_nil(pictures.map { Group.new(pictures: it) }.reduce { |later, earlier| later.moved_since(earlier, ruler: RULER) }) } }

  def test_a_mark_that_doesnt_show_in_both_didnt_move
    hidden = [Look.new(opacity: 0), Look.new(fill: :none), Look.new(effects: [Clip.new(NOTHING)])].map { Styled.new(it, slid(50, 0)) }

    hidden.each { |picture| [[picture, SQUARE], [SQUARE, picture], [picture, Styled.new(picture.look, SQUARE)]].each { |later, earlier| assert_moved 0, later, earlier } }
  end

  def test_an_image_moves_by_its_corners = assert_moved 10, IMAGE.with(x: 6, y: 8), IMAGE

  def test_words_move_by_the_corners_that_a_ruler_says
    small = Words.new(text: "ab", font: FONT, x: 100, y: 100)

    assert_moved 13, small.with(x: 105, y: 112), small
    assert_moved Math.hypot(20, 10), small.with(font: FONT.with(size: 40)), small
  end

  def test_words_cant_say_how_far_they_moved_without_a_ruler
    words = Words.new(text: "ab", font: FONT, x: 100, y: 100)

    [[words, words], [SQUARE, words], [words, SQUARE]].each { |later, earlier| assert_match(/put a Rostrum::Path .* or give a ruler/, assert_raises(ArgumentError) { later.moved_since(earlier) }.message) }
  end

  def test_only_a_picture_can_be_the_earlier_one = assert_match(/\Amoved_since takes a picture, not nil/, assert_raises(ArgumentError) { SQUARE.moved_since(nil) }.message)

  private def slid(right, down) = Placed.new(Matrix.translation(right, down), SQUARE)

  private def both(*pictures) = Group.new(pictures:)

  # A curve whose first control point is +down+.
  private def bent(down) = Styled.new(Look.new(stroke: RED), Path.new(commands: [[:move, 0, 0], [:cubic, 0, down, 10, 0, 10, 0]]))

  private def assert_moved(far, later, earlier, delta = 1e-6) = assert_in_delta far, later.moved_since(earlier, ruler: RULER), delta
end
