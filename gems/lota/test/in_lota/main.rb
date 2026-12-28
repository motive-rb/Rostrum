# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# How paths come out of a real Lota, pixel by pixel. This is a game, since Lota
# draws only in one: `lota gems/lota/test/in_lota` runs its tests, and exits 1
# when one fails. The gate runs none of them.
$LOAD_PATH.unshift(*%w[rostrum lota].map { File.expand_path("../../../#{it}/lib", __dir__) })
require "minitest"
require "rostrum/lota"

class PathsInLotaTest < Minitest::Test
  include Rostrum

  RED = Color.new(red: 255, green: 0, blue: 0)
  STAGE = Stage.new(100, 100, Color.new(red: 255, green: 255, blue: 255))
  # Its middle is a hole by either rule, since the inner square goes the other way
  # round, as the inside of a letter does in a font.
  RING = Path.new(commands: [[:move, 20, 20], [:line, 80, 20], [:line, 80, 80], [:line, 20, 80], [:close], [:move, 40, 40], [:line, 40, 60], [:line, 60, 60], [:line, 60, 40], [:close]])
  CHECK = Path.new(commands: [[:move, 20, 50], [:line, 45, 75], [:line, 80, 25]])
  SQUARE = Rect.new(30, 30, 40, 40)
  # Two lines that cross in the middle, drawn in one go.
  CROSS = Path.new(commands: [[:move, 20, 20], [:line, 80, 80], [:line, 80, 20], [:line, 20, 80]])
  # Drawn in one line, it winds twice round its middle.
  STAR = [[:move, 50, 10], [:line, 74, 82], [:line, 12, 38], [:line, 88, 38], [:line, 26, 82], [:close]].freeze

  # A picture as it is, and as the window that a red frame shows through.
  WAYS = { "" => :itself, "_in_a_window" => -> (window) { Styled.new(Look.new(fill: RED, effects: [Clip.new(window)]), STAGE.whole) } }.freeze

  WAYS.each do |where, way|
    draw = way.to_proc
    # On the ring, outside it, and in the middle of its hole.
    define_method(:"test_a_hole_isnt_filled#{where}") { assert_equal %w[red white white], pixels(draw.call(Styled.new(Look.new(fill: RED), RING)), [30, 50], [10, 50], [50, 50]) }

    # On one of its lines, outside it, and halfway between its ends.
    define_method(:"test_an_open_line_isnt_closed#{where}") { assert_equal %w[red white white], pixels(draw.call(line(CHECK, 8)), [33, 63], [10, 10], [50, 37]) }

    # The square's corner is at 30, 30, and half its line is 10 wide: 9 pixels from
    # the corner, outside the line, and 12 pixels from the corner.
    define_method(:"test_a_corner_is_round#{where}") { assert_equal %w[red white white], pixels(draw.call(line(SQUARE, 20)), [23, 23], [10, 10], [21, 21]) }

    # The line ends at 80, 25, and half of it is 4 wide: 3 pixels beyond the end,
    # outside the line, and 8 pixels beyond the end.
    define_method(:"test_an_end_is_round#{where}") { assert_equal %w[red white white], pixels(draw.call(line(CHECK, 8)), [81, 22], [10, 10], [86, 20]) }

    # A dot of 0.8 by a matrix that makes it 80: all round it, 2 pixels inside its
    # edge, and 2 pixels outside.
    define_method(:"test_an_end_is_round_at_the_size_that_a_matrix_gives_it#{where}") do
      dot = Placed.new(Matrix.new(100, 0, 0, 100, 0, 0), line(Path.new(commands: [[:move, 0.5, 0.5], [:line, 0.5, 0.5]]), 0.8))
      inside, outside = [38, 42].map { |far| (0...32).map { [50 + (far * Math.cos(it * Math::PI / 16)), 50 + (far * Math.sin(it * Math::PI / 16))].map(&:floor) } }

      assert_equal [%w[red], %w[white]], [inside, outside].map { pixels(draw.call(dot), *it).uniq }
    end

    # A circle with a radius of 1, by a matrix that makes it 50,000 pixels, and its
    # edge through the middle of the frame: 3 pixels inside it, and 3 outside.
    define_method(:"test_a_curve_is_smooth_at_the_size_that_a_matrix_gives_it#{where}") do
      far = 4.0 / 3.0 * (Math.sqrt(2.0) - 1.0)
      circle = Path.new(commands: [[:move, 1, 0], [:cubic, 1, far, far, 1, 0, 1], [:cubic, -far, 1, -1, far, -1, 0], [:cubic, -1, -far, -far, -1, 0, -1], [:cubic, far, -1, 1, -far, 1, 0]])
      right, down = [Math.cos(0.05), Math.sin(0.05)].map { it * 50_000 }

      assert_equal %w[red white], pixels(draw.call(Styled.new(Look.new(fill: RED), Placed.new(Matrix.new(50_000, 0, 0, 50_000, 50 - right, 50 - down), circle))), [47, 50], [53, 50])
    end

    # On a side, where two sides cross, at a corner, and at an end.
    define_method(:"test_a_see_through_line_is_as_opaque_everywhere#{where}") do
      colors = pixels(draw.call(line(CROSS, 10, RED.with(alpha: 0.5))), [35, 35], [50, 50], [80, 80], [20, 80])

      assert_equal [1, false], [colors.uniq.size, %w[red white].include?(colors.first)]
    end

    # In its middle, in its top point, and in the notch between its two lowest.
    define_method(:"test_a_path_is_filled_where_it_winds_round#{where}") { assert_equal %w[red red white], pixels(draw.call(Styled.new(Look.new(fill: RED), Path.new(commands: STAR))), [50, 50], [50, 25], [50, 75]) }
    define_method(:"test_a_path_is_filled_where_it_winds_round_an_odd_number_of_times#{where}") { assert_equal %w[white red white], pixels(draw.call(Styled.new(Look.new(fill: RED), Path.new(commands: STAR, fill_rule: :evenodd))), [50, 50], [50, 25], [50, 75]) }
  end

  private def line(shape, width, color = RED) = Styled.new(Look.new(fill: :none, stroke: color, stroke_width: width), shape)

  # The color of each of +points+ in a frame of +picture+.
  private def pixels(picture, *points)
    frame = nil
    Rostrum::Lota::Camera.new(lota: ::Lota, fonts: {}).shoot(STAGE, [picture]) { frame = it }
    points.map { |x, y| frame.bytes.byteslice(((y * 100) + x) * 4, 3).bytes }.map { { [255, 0, 0] => "red", [255, 255, 255] => "white" }.fetch(it, it.inspect) }
  end
end

def Lota.load = Lota::Event.quit(Minitest.run([]) ? 0 : 1)
