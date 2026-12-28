# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Nothing but Rostrum's own values gets into a picture.
class MadeOfTest < Minitest::Test
  include Rostrum

  Shape = Data.define(:commands)
  Transform = Data.define(:a, :b, :c, :d, :e, :f)

  SQUARE = Rect.new(0.0, 0.0, 1.0, 1.0)
  FONT = Font.new(family: "Menlo", size: 46.0)
  RED = Color.new(red: 255, green: 0, blue: 0)

  # Each value a picture is made of, with what makes one that fits.
  FITTING = {
    Rect => { x: 0.0, y: 0.0, width: 1.0, height: 1.0 },
    Path => { commands: [[:move, 0, 0]], fill_rule: :evenodd },
    Words => { text: "$", font: FONT, x: 0.0, y: 0.0 },
    Image => { png: "png", x: 0.0, y: 0.0, width: 1.0, height: 1.0 },
    Placed => { matrix: Matrix.translation(1.0, 1.0), picture: SQUARE },
    Styled => { look: Look.new, picture: SQUARE },
    Group => { pictures: [SQUARE], look: Look.new },
    Look => { fill: RED, stroke: :none, stroke_width: 1.0, opacity: 0.5, effects: [Clip.new(SQUARE), Shadow.new(color: RED)], blend: :add },
    Shadow => { right: 1.0, down: 1.0, blur: 1.0, color: RED, opacity: 1.0 },
    Clip => { window: SQUARE },
    Matrix => { a: 1.0, b: 0.0, c: 0.0, d: 1.0, e: 0.0, f: 0.0 },
    Color => { red: 0, green: 0, blue: 0, alpha: 1.0 },
    Font => { family: "Menlo", size: 1.0, weight: 400, spacing: 0.0 },
  }.freeze

  # What fits no member of a value.
  STRANGER = Object.new.freeze

  FITTING.each do |kind, members|
    short = kind.name.split("::").last

    members.each_key do |name|
      define_method(:"test_a_#{short.downcase}s_#{name}_takes_no_stranger") do
        said = (name == :commands) ? "A path takes an Array of commands" : "#{short}'s #{name} takes"
        assert_refused(said, "not an Object") { kind.new(**members, name => STRANGER) }
      end
    end
  end

  def test_each_value_is_made_of_what_fits_it = FITTING.each { |kind, members| assert_kind_of kind, kind.new(**members) }

  def test_a_number_is_needed_where_one_counts = [nil, "1", Complex(1, 1)].each { |number| assert_refused("Rect's x takes a real number") { Rect.new(number, 0.0, 1.0, 1.0) } }

  def test_a_color_or_a_font_counts_in_numbers_alone
    assert_refused("Color's red takes a real number", "not a String") { Color.new("255", 0, 0) }
    assert_refused("Font's weight takes a real number", "not nil") { Font.new(family: "Menlo", size: 1.0, weight: nil) }
  end

  def test_a_look_may_leave_out_what_is_as_around_it = assert_kind_of Look, Look.new(fill: nil, stroke: nil, stroke_width: nil, opacity: nil, blend: nil)

  def test_a_look_blends_in_the_two_ways_it_has = assert_refused("Look's blend takes :multiply, :add, or nil, not :screen") { Look.new(blend: :screen) }

  def test_a_matrix_of_another_gem_is_refused_with_the_way_to_make_one = assert_refused("Placed's matrix takes a Rostrum::Matrix, not a MadeOfTest::Transform", "Rostrum::Matrix.of makes one from anything with a to f") { Placed.new(Transform.new(1, 0, 0, 1, 0, 0), SQUARE) }

  def test_a_shape_of_another_gem_is_refused_with_the_way_to_make_a_path
    shape = Shape.new([[:close]])

    [-> { Group.new(pictures: [shape]) }, -> { Placed.new(Matrix.translation(0.0, 0.0), shape) }, -> { Styled.new(Look.new, shape) }, -> { Clip.new(shape) }].each do |making|
      assert_refused("takes a picture, not a MadeOfTest::Shape", "Rostrum::Path.of makes one from anything with commands", &making)
    end
  end

  def test_a_group_takes_an_array_of_pictures
    assert_refused("Group's pictures takes an Array of pictures, not nil") { Group.new(pictures: nil) }
    assert_refused("Group's pictures[1] takes a picture, not nil") { Group.new(pictures: [SQUARE, nil]) }
  end

  def test_a_look_takes_effects_alone = assert_refused("Look's effects[0] takes a Shadow or a Clip, not a Rostrum::Rect") { Look.new(effects: [SQUARE]) }

  def test_a_look_paints_in_a_color_or_not_at_all
    assert_refused("Look's fill takes a Rostrum::Color, :none, or nil, not a String") { Look.new(fill: "#ff0000") }
    assert_refused("not :clear") { Look.new(stroke: :clear) }
  end

  def test_a_path_takes_its_four_steps_alone
    assert_refused("command 1 is [:quad, 1, 2, 3, 4]") { Path.new(commands: [[:move, 0, 0], [:quad, 1, 2, 3, 4]]) }
    assert_refused("Path's fill_rule takes :nonzero or :evenodd, not :winding") { Path.new(commands: [], fill_rule: :winding) }
  end

  def test_a_path_starts_with_a_move
    assert_refused("A path starts with [:move, x, y], and this one starts with [:line, 1, 1]") { Path.new(commands: [[:line, 1, 1], [:line, 5, 5]]) }
    assert_refused("this one starts with [:close]") { Path.of(Shape.new([[:close]])) }
  end

  def test_a_copy_with_a_stranger_is_refused_too = assert_refused("Rect's x takes a real number") { SQUARE.with(x: nil) }

  def test_a_member_that_no_value_has_is_refused_as_data_refuses_it = assert_refused("unknown keyword: :z") { Rect.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0, z: 0.0) }

  private def assert_refused(*said, &)
    message = assert_raises(ArgumentError, &).message
    said.each { assert_includes message, it }
  end
end
