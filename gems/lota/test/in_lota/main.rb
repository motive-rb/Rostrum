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
  # Drawn in one line, it winds twice round its middle.
  STAR = [[:move, 50, 10], [:line, 74, 82], [:line, 12, 38], [:line, 88, 38], [:line, 26, 82], [:close]].freeze

  # A picture as it is, and as the window that a red frame shows through.
  WAYS = { "" => :itself, "_in_a_window" => -> (window) { Styled.new(Look.new(fill: RED, effects: [Clip.new(window)]), STAGE.whole) } }.freeze

  WAYS.each do |where, way|
    draw = way.to_proc
    # On the ring, outside it, and in the middle of its hole.
    define_method(:"test_a_hole_isnt_filled#{where}") { assert_equal %w[red white white], pixels(draw.call(Styled.new(Look.new(fill: RED), RING)), [30, 50], [10, 50], [50, 50]) }

    # In its middle, in its top point, and in the notch between its two lowest.
    define_method(:"test_a_path_is_filled_where_it_winds_round#{where}") { assert_equal %w[red red white], pixels(draw.call(Styled.new(Look.new(fill: RED), Path.new(commands: STAR))), [50, 50], [50, 25], [50, 75]) }
    define_method(:"test_a_path_is_filled_where_it_winds_round_an_odd_number_of_times#{where}") { assert_equal %w[white red white], pixels(draw.call(Styled.new(Look.new(fill: RED), Path.new(commands: STAR, fill_rule: :evenodd))), [50, 50], [50, 25], [50, 75]) }
  end

  # The color of each of +points+ in a frame of +picture+.
  private def pixels(picture, *points)
    frame = nil
    Rostrum::Lota::Camera.new(lota: ::Lota, fonts: {}).shoot(STAGE, [picture]) { frame = it }
    points.map { |x, y| frame.bytes.byteslice(((y * 100) + x) * 4, 3).bytes }.map { { [255, 0, 0] => "red", [255, 255, 255] => "white" }.fetch(it, it.inspect) }
  end
end

def Lota.load = Lota::Event.quit(Minitest.run([]) ? 0 : 1)
