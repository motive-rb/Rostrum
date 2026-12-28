# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A picture's shapes, each where it ends up, in the look it ends up in.
class OutlinesTest < Minitest::Test
  include Rostrum

  RED = Color.new(255, 0, 0)
  SQUARE = Rect.new(10.0, 20.0, 5.0, 5.0)
  CORNERS = [[:move, 10.0, 20.0], [:line, 15.0, 20.0], [:line, 15.0, 25.0], [:line, 10.0, 25.0], [:close]].freeze
  WORDS = Words.new(text: "$", font: Font.new(family: "Menlo", size: 46.0), x: 0.0, y: 0.0)
  DOUBLED = Matrix.scale(2.0)
  QUARTER = Matrix.rotation(90)

  def test_a_shape_alone_is_its_path_in_the_look_around_everything = assert_equal [Styled.new(Look::AROUND, Path.new(commands: CORNERS))], SQUARE.outlines

  def test_shapes_come_in_the_order_they_are_drawn
    line = Path.new(commands: [[:move, 0, 0], [:line, 1, 1]])
    picture = Group.new(pictures: [Styled.new(Look.new(fill: RED), SQUARE), Group.new(pictures: [line, SQUARE])])

    assert_equal [CORNERS, line.commands, CORNERS], picture.outlines.map { it.picture.commands }
    assert_equal [RED, Color::BLACK, Color::BLACK], picture.outlines.map { it.look.fill }
  end

  def test_a_shape_is_where_every_matrix_around_it_puts_it
    picture = Placed.new(Matrix.translation(100, 0), Group.new(pictures: [Placed.new(DOUBLED, SQUARE)]))

    assert_equal [[:move, 120.0, 40.0], [:line, 130.0, 40.0], [:line, 130.0, 50.0], [:line, 120.0, 50.0], [:close]], only(picture).picture.commands
  end

  def test_a_curves_control_points_go_where_the_matrix_puts_them
    curve = Path.new(commands: [[:move, 0, 0], [:cubic, 1, 0, 2, 1, 3, 3]], fill_rule: :evenodd)

    assert_equal Path.new(commands: [[:move, 0, 0], [:cubic, 0, 1, -1, 2, -3, 3]], fill_rule: :evenodd), only(Placed.new(QUARTER, curve)).picture
  end

  def test_a_look_has_the_paints_of_those_around_it_and_a_line_as_wide_as_the_matrix_makes_it
    around = Look.new(stroke: RED, stroke_width: 3.0)
    picture = Styled.new(around, Placed.new(DOUBLED, Styled.new(Look.new(fill: :none), SQUARE)))

    assert_equal Look.new(fill: :none, stroke: RED, stroke_width: 6.0), only(picture).look
  end

  def test_a_line_under_a_matrix_that_stretches_one_way_more_is_as_wide_as_keeps_its_area = assert_in_delta 6.0, only(Placed.new(Matrix.new(4, 0, 0, 9, 0, 0), SQUARE)).look.stroke_width

  def test_opacities_multiply = assert_in_delta 0.125, only(Styled.new(Look.new(opacity: 0.5), Group.new(pictures: [Styled.new(Look.new(fill: RED), SQUARE)], look: Look.new(opacity: 0.25)))).look.opacity

  def test_effects_come_innermost_first_each_as_it_is_on_the_frame
    shadow = Shadow.new(color: RED, right: 3.0, down: 1.0, blur: 4.0, opacity: 0.5)
    window = Clip.new(SQUARE)
    turn = QUARTER * DOUBLED
    picture = Styled.new(Look.new(effects: [window]), Placed.new(turn, Styled.new(Look.new(effects: [shadow, window]), SQUARE)))

    assert_equal [Shadow.new(color: RED, right: -2.0, down: 6.0, blur: 8.0, opacity: 0.5), Clip.new(Placed.new(turn, SQUARE)), window], only(picture).look.effects
  end

  def test_the_blend_is_the_outermost = assert_equal %i[add multiply], [Look.new, Look.new(blend: :multiply)].map { |around| only(Styled.new(around, Styled.new(Look.new(blend: :add), SQUARE))).look.blend }

  def test_outlines_drawn_as_a_picture_have_themselves_for_outlines
    look = Look.new(stroke: RED, opacity: 0.5, effects: [Clip.new(SQUARE), Shadow.new(color: RED, right: 1.0)], blend: :add)
    outlines = Placed.new(QUARTER, Group.new(pictures: [SQUARE, Placed.new(DOUBLED, SQUARE)], look:)).outlines

    assert_equal outlines, Group.new(pictures: outlines).outlines
  end

  def test_an_image_is_no_shape_and_nothing_has_no_shapes = assert_equal [[], []], [Image.new(png: "png", x: 0, y: 0, width: 1, height: 1), Group.new(pictures: [])].map(&:outlines)

  def test_words_have_to_be_outlined_first
    message = assert_raises(ArgumentError) { Group.new(pictures: [SQUARE, Placed.new(DOUBLED, WORDS)]).outlines }.message

    assert_equal 'Words can\'t say what their outlines are, since the camera has the font: put a Rostrum::Path of the letters in place of the words "$"', message
  end

  private def only(picture)
    outlines = picture.outlines

    assert_equal 1, outlines.size
    outlines.first
  end
end
