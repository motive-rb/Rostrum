# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The box that a picture touches.
class BoundsTest < Minitest::Test
  include Rostrum

  RED = Color.new(255, 0, 0)
  CLEAR = Color.new(255, 0, 0, 0.0)
  SQUARE = Rect.new(10.0, 20.0, 10.0, 10.0)
  NOTHING = Group.new(pictures: [])
  LINE = Look.new(fill: :none, stroke: RED, stroke_width: 4.0)
  WORDS = Words.new(text: "Cutter", font: Font.new(family: "Menlo", size: 20.0), x: 100.0, y: 50.0)

  UNMEASURED = 'Words can\'t say how far they reach, since the camera has the font: put a Rostrum::Path of the letters in place of the words "Cutter", or give a ruler, such as the camera, as ruler:'

  # A ruler whose letters are all 12 pixels wide.
  RULER = Data.define do
    def width(text, _font) = text.size * 12.0
    def metrics(_font) = Rostrum::Metrics.new(ascent: 15.5, descent: 4.5, cap_height: 11.0)
  end.new

  def test_a_rectangle_reaches_as_far_as_it_goes = assert_equal SQUARE, SQUARE.bounds

  def test_a_picture_reaches_around_all_that_it_draws = assert_reaches [10, 20, 90, 60], Group.new(pictures: [SQUARE, NOTHING, Rect.new(60, 70, 40, 10)])

  def test_a_turned_rectangle_reaches_to_its_corners
    side = 10 * Math.sqrt(2)

    assert_reaches [15 - (side / 2), 25 - (side / 2), side, side], Placed.new(Matrix.rotation(45, about: SQUARE.middle), SQUARE)
  end

  def test_a_rectangle_of_a_size_below_0_reaches_back = assert_reaches [5, 0, 5, 20], Rect.new(10, 20, -5, -20)

  def test_a_line_counts_at_its_width = assert_reaches [8, 18, 14, 14], Styled.new(LINE, SQUARE)

  def test_a_line_is_as_wide_as_the_matrix_makes_it
    assert_reaches [16, 36, 28, 28], Placed.new(Matrix.scale(2), Styled.new(LINE, SQUARE))
    assert_reaches [24, 18, 42, 14], Styled.new(LINE, Placed.new(Matrix.new(3, 0, 0, 1, 0, 0), SQUARE))
  end

  def test_an_open_line_reaches_as_far_as_its_round_ends = assert_reaches [-2, -2, 14, 4], Styled.new(LINE, Path.new(commands: [[:move, 0, 0], [:line, 10, 0]]))

  def test_a_curve_reaches_as_far_as_it_goes_and_not_to_its_control_points = assert_reaches [0, 0, 100, 75], arch

  def test_a_turned_curve_reaches_as_far_as_it_goes
    kappa = 0.5522847498
    circle = [[:move, 1, 0], [:cubic, 1, kappa, kappa, 1, 0, 1], [:cubic, -kappa, 1, -1, kappa, -1, 0], [:cubic, -1, -kappa, -kappa, -1, 0, -1], [:cubic, kappa, -1, 1, -kappa, 1, 0], [:close]]

    assert_reaches [-100, -100, 200, 200], Placed.new(Matrix.rotation(30) * Matrix.scale(100), Path.new(commands: circle)), 0.04
  end

  def test_a_move_draws_nothing = assert_reaches [0, 0, 10, 10], Styled.new(Look.new(stroke: CLEAR), Path.new(commands: [[:move, 0, 0], [:line, 10, 0], [:line, 10, 10], [:close], [:move, 500, 500]]))

  def test_a_line_goes_on_from_where_an_outline_was_closed = assert_reaches [-2, -2, 34, 14], Styled.new(LINE, Path.new(commands: [[:move, 0, 0], [:line, 10, 0], [:line, 10, 10], [:close], [:line, 30, 0]]))

  def test_a_path_that_starts_without_a_move_starts_at_its_first_point = assert_reaches [5, 5, 10, 10], Path.new(commands: [[:line, 5, 5], [:line, 15, 5], [:line, 15, 15]])

  {
    "an_empty_group" => NOTHING,
    "no_paint" => Styled.new(Look.new(fill: :none), SQUARE),
    "a_clear_paint" => Styled.new(Look.new(fill: CLEAR, stroke: CLEAR), SQUARE),
    "a_line_of_no_width" => Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 0), Path.new(commands: [[:move, 0, 0], [:line, 9, 9]])),
    "no_opacity" => Styled.new(Look.new(opacity: 0), SQUARE),
    "a_matrix_that_flattens" => Placed.new(Matrix.rotation(30) * Matrix.new(1, 0, 0, 0, 0, 0), Styled.new(LINE, SQUARE)),
    "the_inside_of_a_straight_line" => Path.new(commands: [[:move, 0.1, 0.1], [:line, 0.7, 0.3], [:line, 1.3, 0.5]]),
    "a_path_that_only_closes" => Styled.new(LINE, Path.new(commands: [[:close]])),
    "a_rectangle_of_no_width" => Rect.new(10, 10, 0, 50),
    "an_empty_path" => Styled.new(LINE, Path.new(commands: [])),
    "an_image_of_no_height" => Image.new(png: "png", x: 0, y: 0, width: 10, height: 0),
    "a_window_on_nothing" => Styled.new(Look.new(effects: [Clip.new(NOTHING)]), SQUARE),
    "a_window_elsewhere" => Styled.new(Look.new(effects: [Clip.new(Rect.new(20, 20, 9, 9))]), SQUARE),
    "a_shadow_of_nothing" => Styled.new(Look.new(effects: [Shadow.new(color: RED, right: 5, blur: 9)]), NOTHING),
    "words_of_spaces" => Words.new(text: " \u00A0", font: WORDS.font, x: 0, y: 0),
  }.each { |name, picture| define_method(:"test_#{name}_reaches_nowhere") { assert_nil picture.bounds } }

  def test_a_shadow_counts_where_it_falls = assert_reaches [10, 15, 30, 15], shaded(Shadow.new(color: RED, right: 20, down: -5))

  def test_a_shadow_counts_as_far_as_its_blur_shows = assert_reaches [4, 14, 22, 22], shaded(Shadow.new(color: RED, blur: 4))

  def test_a_shadow_that_is_clear_doesnt_count = [Shadow.new(color: CLEAR, right: 9), Shadow.new(color: RED, right: 9, opacity: 0)].each { assert_reaches [10, 20, 10, 10], shaded(it) }

  def test_a_shadow_is_turned_and_stretched_with_its_look
    falling = shaded(Shadow.new(color: RED, right: 20))

    assert_reaches [-30, 10, 10, 30], Placed.new(Matrix.rotation(90), falling)
    assert_reaches [12, 14, 36, 22], Placed.new(Matrix.new(2, 0, 0, 1, 0, 0), Styled.new(Look.new(effects: [Shadow.new(color: RED, blur: 4)]), Rect.new(12, 20, 6, 10)))
  end

  def test_a_clip_leaves_what_is_inside_its_window = assert_reaches [15, 25, 5, 5], clipped(Rect.new(15, 25, 50, 50))

  def test_a_window_reaches_as_far_as_what_it_draws = assert_reaches [13, 20, 4, 10], clipped(Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 4), Path.new(commands: [[:move, 15, 0], [:line, 15, 90]])))

  def test_each_part_of_a_window_shows_what_is_in_it = assert_nil clipped(Group.new(pictures: [Rect.new(0, 0, 5, 90), Rect.new(50, 0, 5, 90)])).bounds

  def test_a_window_is_filled_whatever_is_around_the_clip = assert_reaches [10, 20, 5, 10], Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 9), Styled.new(Look.new(fill: RED, stroke: :none, effects: [Clip.new(Rect.new(0, 0, 15, 90))]), SQUARE))

  def test_a_window_is_under_the_matrix_that_its_look_is_under = assert_reaches [110, 20, 5, 10], Placed.new(Matrix.translation(100, 0), clipped(Rect.new(0, 0, 15, 90)))

  def test_effects_count_in_their_order
    shadow = Shadow.new(color: RED, right: 20)
    clip = Clip.new(Rect.new(0, 0, 15, 90))

    assert_reaches [10, 20, 25, 10], Styled.new(Look.new(effects: [clip, shadow]), SQUARE)
    assert_reaches [10, 20, 5, 10], Styled.new(Look.new(effects: [shadow, clip]), SQUARE)
  end

  def test_a_blend_reaches_as_far_as_any_layer = assert_reaches [10, 20, 10, 10], Group.new(pictures: [SQUARE], look: Look.new(blend: :multiply))

  def test_an_image_reaches_as_far_as_it_is_drawn_in_any_look = assert_reaches [1, 2, 3, 4], Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 9), Image.new(png: "png", x: 1, y: 2, width: 3, height: 4))

  def test_words_reach_as_far_as_a_ruler_says = assert_equal Rect.new(64, 40, 72, 20), WORDS.bounds(ruler: RULER)

  def test_words_in_a_window_are_measured_too = assert_equal Rect.new(64, 40, 6, 20), Styled.new(Look.new(effects: [Clip.new(WORDS)]), Rect.new(0, 0, 70, 90)).bounds(ruler: RULER)

  def test_words_cant_say_how_far_they_reach_without_a_ruler = [WORDS, Group.new(pictures: [SQUARE, WORDS]), clipped(WORDS)].each { |picture| assert_equal UNMEASURED, assert_raises(ArgumentError) { picture.bounds }.message }

  def test_the_box_is_a_picture_like_any_other = assert_equal [[15.0, 25.0], SQUARE], SQUARE.bounds.then { [it.middle, it.bounds] }

  # A curve whose middle is three quarters of the way to its control points.
  private def arch = Path.new(commands: [[:move, 0, 0], [:cubic, 0, 100, 100, 100, 100, 0]])

  private def shaded(shadow) = Styled.new(Look.new(effects: [shadow]), SQUARE)

  private def clipped(window) = Styled.new(Look.new(effects: [Clip.new(window)]), SQUARE)

  private def assert_reaches(expected, picture, delta = 1e-6) = expected.zip(picture.bounds.to_a).each { |wanted, found| assert_in_delta wanted, found, delta, "#{expected} isn't #{picture.bounds}" }
end
