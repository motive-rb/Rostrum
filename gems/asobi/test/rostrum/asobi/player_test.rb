# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"
require "test_helper"

# What asobi's player, with its scripts edited, asks of a browser's canvases to
# draw a look, through a stand-in for them (test/stand_in/canvas.js).
class PlayerTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(400, 300, Color.new(255, 255, 255))
  SQUARE = Rect.new(100.0, 100.0, 80.0, 80.0)
  RED = Color.new(255, 0, 0)
  STAND_IN = File.read(File.expand_path("../../stand_in/canvas.js", __dir__))
  PLAYER = ::Asobi::Reel.inline_js(::Asobi::Reel::PAINTER.find { it.end_with?("paint.js") })

  def test_a_plain_window_cuts_along_its_outline = assert_equal [1, 0], ways_through(SQUARE)

  {
    "a line" => { fill: :none, stroke: RED, stroke_width: 20.0 },
    "a line round its fill" => { stroke: RED, stroke_width: 20.0 },
    "a color you can see through" => { fill: Color.new(0, 0, 0, 0.5) },
    "an opacity" => { opacity: 0.5 },
  }.each do |name, look|
    define_method(:"test_a_window_with_#{name.tr(' ', '_')}_is_painted_and_shows_as_much") { assert_equal [0, 1], ways_through(Styled.new(Look.new(**look), SQUARE)) }
  end

  # asobi guesses that ten letters 40 high are 240 wide. In a browser, ten Ws of a
  # bold font are 377.
  def test_words_in_a_look_are_drawn_whole_however_wide_their_letters
    words = Words.new(text: "WWWWWWWWWW", font: Font.new(family: "Helvetica", size: 40.0), x: 200.0, y: 150.0)
    cast = drawn(Styled.new(Look.new(effects: [Shadow.new(color: RED, down: 30.0)]), words))

    assert_operator layers(cast).first.first, :>=, 377
  end

  def test_a_shadow_after_another_has_room_for_both
    shadow = Shadow.new(color: RED, right: 50.0)
    cast = drawn(Styled.new(Look.new(effects: [shadow, shadow]), SQUARE))

    assert_operator layers(cast).first.first, :>=, 180
  end

  def test_a_shadow_blurs_evenly_under_a_matrix_that_stretches_evenly
    calls = drawn(Placed.new(Matrix.new(0.0, 2.0, -2.0, 0.0, 300.0, 0.0), soft_shadow))

    assert_equal [[8], []], [values(calls, "shadowBlur"), leaning(calls)]
  end

  # Twice as wide and half as tall, so half as wide and twice as tall while it
  # blurs.
  def test_a_shadow_blurs_before_a_matrix_stretches_it_one_way
    calls = drawn(Placed.new(Matrix.new(2.0, 0.0, 0.0, 0.5, 0.0, 0.0), soft_shadow))

    assert_equal [[4], [[0.5, 0.0, 0.0, 2.0], [2.0, 0.0, 0.0, 0.5]]], [values(calls, "shadowBlur"), leaning(calls)]
  end

  def test_a_turned_blur_stretches_along_its_turn
    half = Math.sqrt(0.5)
    calls = drawn(Placed.new(Matrix.new(4.0 * half, 4.0 * half, -half, half, 0.0, 0.0), soft_shadow))

    leaning(calls).last.zip([2.0 * half, 2.0 * half, -0.5 * half, 0.5 * half]) { |drawn, expected| assert_in_delta expected, drawn }
  end

  def test_light_is_added_to_what_is_under_it = assert_includes values(drawn(Styled.new(Look.new(blend: :add), SQUARE)), "globalCompositeOperation"), "lighter"

  def test_asobis_check_lets_added_light_through
    reel = Rostrum::Asobi::Paper.new(STAGE).reel(Rostrum::Asobi::Writer.art(Styled.new(Look.new(blend: :add), SQUARE)))
    script = "#{::Asobi::Reel.inline_js(::Asobi::Reel::PAINTER.first)}\nconsole.log(JSON.stringify(module.exports.reel(#{JSON.generate(reel)}).scene))"

    assert_equal reel.fetch("scene"), JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
  end

  # At four times its size, rounding the lines there would stand the words
  # elsewhere than rounding them at the size of their font.
  def test_words_stand_in_one_place_however_large_they_are_drawn
    skip "Fails until issue 24 is fixed: https://github.com/motive-rb/Rostrum/issues/24"
    words = Words.new(text: "H", font: Font.new(family: "Menlo", size: 10.0), x: 100.0, y: 50.0)
    baselines = [1.0, 4.0].map { values(drawn(Placed.new(Matrix.scale(it), words)), "fillText") }

    assert_equal [[3.5], [3.5]], baselines
  end

  private def soft_shadow = Styled.new(Look.new(effects: [Shadow.new(color: RED, blur: 4.0)]), SQUARE)

  # How many windows cut along an outline, and how many keep what lies on them.
  private def ways_through(window)
    calls = drawn(Styled.new(Look.new(fill: RED, effects: [Clip.new(window)]), Group.new(pictures: [SQUARE, SQUARE])))
    [calls.count { |call| call[1] == "clip" && call.size == 4 }, values(calls, "globalCompositeOperation").count("source-in")]
  end

  # The size of each layer, which the player cuts to a rectangle from its corner.
  private def layers(calls) = calls.select { |call| call[1] == "clip" && call.size == 3 }.map { it[2].first.last(2) }

  # The linear parts of the matrices that images are drawn under, but for moves.
  private def leaning(calls)
    matrix = nil
    calls.filter_map do |_, name, *values|
      matrix = values.first(4) if name == "setTransform"
      matrix if name == "drawImage" && matrix != [1, 0, 0, 1]
    end
  end

  private def values(calls, name) = calls.select { it[1] == name }.map(&:last)

  private def drawn(picture)
    reel = Rostrum::Asobi::Paper.new(STAGE).reel(Rostrum::Asobi::Writer.art(picture))
    script = "#{STAND_IN}\n#{PLAYER}\nconsole.log(JSON.stringify(draw(#{JSON.generate(reel)}, 400, 300)))"
    JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
  end
end
