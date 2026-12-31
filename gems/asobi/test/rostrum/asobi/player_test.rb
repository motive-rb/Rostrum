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

  # Four letters 40 wide, each with 60 after it.
  def test_words_in_a_look_are_drawn_whole_however_far_apart_their_letters = assert_operator layer_of("Wide", Font.new(family: "Helvetica", size: 40.0, spacing: 60.0)).first, :>=, 400

  # asobi leaves 0.8 of the words' size above their middle, and Zapfino's d goes up by
  # more than all of it.
  def test_words_in_a_look_are_drawn_whole_however_far_up_their_letters_go = assert_operator layer_of("Zfgyd", Font.new(family: "Zapfino", size: 40.0)).last, :>=, 120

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

  # A layer is faded before its shadow is cast by keeping a part of what is on it.
  def test_an_opacity_in_a_look_with_a_shadow_fades_the_picture_before_the_shadow_is_cast = assert_equal [1, []], faded(Styled.new(Look.new(opacity: 0.5, effects: [Shadow.new(color: RED)]), SQUARE))

  {
    "a shadow" => Styled.new(Look.new(effects: [Shadow.new(color: RED)]), SQUARE),
    "a shadow that is moved" => Placed.new(Matrix.translation(9.0, 0.0), Styled.new(Look.new(effects: [Shadow.new(color: RED)]), SQUARE)),
    "a blend" => Styled.new(Look.new(blend: :multiply), SQUARE),
  }.each do |name, picture|
    define_method(:"test_an_opacity_round_#{name.tr(' ', '_')}_fades_it_finished") { assert_equal [0, [0.5]], faded(Styled.new(Look.new(opacity: 0.5), picture)) }
  end

  def test_a_blend_in_a_faded_look_mixes_with_nothing_outside_it
    calls = drawn(Styled.new(Look.new(opacity: 0.5), Styled.new(Look.new(blend: :multiply), SQUARE)))

    refute_includes calls.filter_map { |canvas, name, value| canvas if name == "globalCompositeOperation" && value == "multiply" }, 0
  end

  def test_light_is_added_to_what_is_under_it = assert_includes values(drawn(Styled.new(Look.new(blend: :add), SQUARE)), "globalCompositeOperation"), "lighter"

  def test_asobis_check_lets_added_light_through
    reel = Rostrum::Asobi.const_get(:Paper).new(STAGE).reel(Rostrum::Asobi::Writer.art(Styled.new(Look.new(blend: :add), SQUARE)))
    script = "#{::Asobi::Reel.inline_js(::Asobi::Reel::PAINTER.first)}\nconsole.log(JSON.stringify(module.exports.reel(#{JSON.generate(reel)}).scene))"

    assert_equal reel.fetch("scene"), JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
  end

  # At four times its size, rounding the lines there would stand the words
  # elsewhere than rounding them at the size of their font.
  def test_words_stand_in_one_place_however_large_they_are_drawn
    words = Words.new(text: "H", font: Font.new(family: "Menlo", size: 10.0), x: 100.0, y: 50.0)
    baselines = [1.0, 4.0].map { values(drawn(Placed.new(Matrix.scale(it), words)), "fillText") }

    baselines.each { |drawn| assert_in_delta 3.5, drawn.first }
  end

  # Chrome draws letters on the whole pixel nearest their baseline, so a baseline
  # between two is drawn on a whole pixel of a canvas, which goes the rest of the way.
  {
    "between two pixels" => [Matrix.translation(0.0, 0.3), [100.4, 50.3]],
    "just above a pixel" => [Matrix.translation(0.0, -0.3), [100.4, 49.7]],
    "between two pixels, turned to the side" => [Matrix.new(0.0, 1.0, -1.0, 0.0, 200.3, 0.0), [150.3, 100.4]],
    "between two pixels, a little out of level" => [Matrix.new(1.0, 0.0004, 0.0, 1.0, 0.0, 0.26), [100.4, 50.3]],
  }.each do |name, (matrix, spot)|
    define_method(:"test_words_#{name.tr(' ', '_').delete(',')}_are_drawn_on_one_and_moved_there") do
      canvas, there, moved = stood(Placed.new(matrix, standing))

      refute_equal 0, canvas
      assert_operator there.map { (it - it.round).abs }.min, :<, 1e-9
      there.zip(moved, spot) { |at, by, expected| assert_in_delta expected, at + by, 1e-3 }
    end
  end

  {
    "on a whole pixel" => Matrix.translation(0.4, 3.0),
    "leaning" => Matrix.new(1.0, 0.01, 0.0, 1.0, 0.0, 0.3),
  }.each do |name, matrix|
    define_method(:"test_words_#{name.tr(' ', '_')}_are_drawn_where_they_are") { assert_equal [0, [0, 0]], stood(Placed.new(matrix, standing)).values_at(0, 2) }
  end

  # asobi moves eight words on layers, and leans the others to move them.
  def test_every_one_of_many_words_between_two_pixels_is_drawn_level
    calls = drawn(Group.new(pictures: Array.new(9) { Placed.new(Matrix.translation(0.0, it + 0.3), standing) }))

    assert_equal 9, calls.count { it[1] == "fillText" && it[0].positive? }
    assert_empty leaning(calls)
  end

  # The canvas is 300 high, and a layer that moves up by a part of a pixel still has
  # to cover its last row.
  def test_words_across_the_foot_of_the_canvas_are_drawn_down_to_its_last_row
    top, _, height = drawn(Placed.new(Matrix.translation(0.0, 249.7), standing)).find { it[1] == "drawImage" }.last(3)

    assert_operator top + height, :>=, 300
  end

  # Four letters, with their baseline from 80.4 to 120.4 across, 50 down.
  private def standing = Words.new(text: "abcd", font: Font.new(family: "Menlo", size: 10.0), x: 100.4, y: 46.5)

  # Which canvas words are drawn on, where on it, and how far it is moved then.
  private def stood(picture)
    matrix = canvas = there = nil
    moved = [0, 0]
    drawn(picture).each do |number, name, *values|
      case name
      when "setTransform" then matrix = values
      when "fillText"
        canvas = number
        there = [0, 1].map { (matrix[it] * values[1]) + (matrix[it + 2] * values[2]) + matrix[it + 4] }
      when "drawImage" then moved = values[5, 2]
      end
    end
    [canvas, there, moved]
  end

  # How many layers are faded before they are finished, and how opaque each layer
  # is that is finished and then faded.
  private def faded(picture)
    calls = drawn(picture)
    [values(calls, "globalCompositeOperation").count("destination-in"), values(calls, "globalAlpha").uniq - [1]]
  end

  private def soft_shadow = Styled.new(Look.new(effects: [Shadow.new(color: RED, blur: 4.0)]), SQUARE)

  # How many windows cut along an outline, and how many keep what lies on them.
  private def ways_through(window)
    calls = drawn(Styled.new(Look.new(fill: RED, effects: [Clip.new(window)]), Group.new(pictures: [SQUARE, SQUARE])))
    [calls.count { |call| call[1] == "clip" && call.size == 4 }, values(calls, "globalCompositeOperation").count("source-in")]
  end

  # The size of each layer, which the player cuts to a rectangle from its corner.
  private def layers(calls) = calls.select { |call| call[1] == "clip" && call.size == 3 }.map { it[2].first.last(2) }

  # The size of the layer that words in a look with a shadow are drawn on.
  private def layer_of(text, font) = layers(drawn(Styled.new(Look.new(effects: [Shadow.new(color: RED)]), Words.new(text:, font:, x: 200.0, y: 150.0)))).first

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
    reel = Rostrum::Asobi.const_get(:Paper).new(STAGE).reel(Rostrum::Asobi::Writer.art(picture))
    script = "#{STAND_IN}\n#{PLAYER}\nconsole.log(JSON.stringify(draw(#{JSON.generate(reel)}, 400, 300)))"
    JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
  end
end
