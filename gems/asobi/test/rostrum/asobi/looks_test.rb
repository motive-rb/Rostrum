# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Looks in looks, as asobi's Canvas reel draws them: the nodes of its scene, a
# look's node around what is in the look.
class LooksTest < Minitest::Test
  include Rostrum

  RED = Color.new(255, 0, 0)
  BLUE = Color.new(0, 0, 255)
  SQUARE = Rect.new(-1.0, -1.0, 2.0, 2.0)
  WINDOW = Rect.new(-2.0, -2.0, 4.0, 4.0)
  SHADOW = Shadow.new(color: Color::BLACK, right: 5.0)
  # Moved right 5, down 0, not blurred, in the reel's color 0, black.
  CAST = ["shadow", 5, 0, 0, 0].freeze

  def test_a_fill_inside_a_look_stays_when_the_look_has_one_too = [Styled.new(Look.new(fill: BLUE), SQUARE), Group.new(pictures: [SQUARE], look: Look.new(fill: BLUE))].each do |blue|
    assert_equal [[0, 0, 255, 1]], reel(in_look(blue, fill: RED)).fetch("colors")
  end

  def test_a_look_goes_round_a_move_whose_picture_has_one
    moved = Placed.new(Matrix.translation(3.0, 0.0), Styled.new(Look.new(fill: BLUE), SQUARE))

    assert_equal [[0, 0, 255, 1]], reel(in_look(moved, fill: RED)).fetch("colors")
  end

  def test_an_opacity_fades_what_an_opacity_inside_it_faded = assert_equal [0, 0, 0, 0.25], reel(in_look(in_look(SQUARE, opacity: 0.5), opacity: 0.5)).fetch("colors").last

  def test_an_opacity_round_a_shadow_fades_the_two_as_one = assert_equal [{ "alpha" => 0.5 }, { "effects" => [CAST] }], looks(in_look(in_look(SQUARE, effects: [SHADOW]), opacity: 0.5))

  def test_an_opacity_and_a_shadow_in_one_look_are_put_on_in_that_order = assert_equal [{ "alpha" => 0.5, "effects" => [CAST] }], looks(in_look(SQUARE, opacity: 0.5, effects: [SHADOW]))

  def test_each_of_two_shadows_is_cast_the_first_innermost
    down = SHADOW.with(right: 0.0, down: 7.0)

    assert_equal [{ "effects" => [["shadow", 0, 7, 0, 0]] }, { "alpha" => 0.5, "effects" => [CAST] }], looks(in_look(SQUARE, opacity: 0.5, effects: [SHADOW, down]))
  end

  def test_each_of_two_clips_cuts_a_group_too
    clips = [Clip.new(SQUARE), Clip.new(WINDOW)]

    assert_equal [%w[clip], %w[clip]], looks(Group.new(pictures: [SQUARE], look: Look.new(effects: clips))).map { it.fetch("effects").map(&:first) }
  end

  def test_a_shadow_after_a_shadow_and_a_clip_is_cast_by_what_they_left = assert_equal [%w[shadow], %w[shadow clip]], looks(in_look(SQUARE, effects: [SHADOW, Clip.new(WINDOW), SHADOW])).map { it.fetch("effects").map(&:first) }

  def test_different_effects_share_a_layer_in_their_order = assert_equal [%w[clip shadow]], looks(in_look(SQUARE, effects: [Clip.new(WINDOW), SHADOW])).map { it.fetch("effects").map(&:first) }

  def test_a_blend_goes_round_every_layer_of_the_look = assert_equal [{ "effects" => [CAST], "blend" => "multiply" }, { "alpha" => 0.5, "effects" => [CAST] }], looks(in_look(SQUARE, opacity: 0.5, effects: [SHADOW, SHADOW], blend: :multiply))

  def test_a_blend_inside_a_blend_stays
    twice = in_look(Placed.new(Matrix.translation(3.0, 0.0), in_look(SQUARE, blend: :multiply)), blend: :multiply)

    assert_equal [{ "blend" => "multiply" }] * 2, looks(twice)
  end

  def test_light_is_added_by_a_picture_and_by_a_group = [Styled.new(Look.new(blend: :add), SQUARE), Group.new(pictures: [SQUARE], look: Look.new(blend: :add))].each { assert_equal [{ "blend" => "plus-lighter" }], looks(it) }

  def test_a_blend_that_the_gem_doesnt_know_is_refused = assert_equal "rostrum-asobi can't draw the blend :screen", assert_raises(ArgumentError) { Rostrum::Asobi.const_get(:Blending).name(:screen) }.message

  def test_a_drawing_that_asobi_saves_adds_light_too = assert_includes Rostrum::Asobi::Writer.art(in_look(SQUARE, blend: :add)).to_svg, "mix-blend-mode:plus-lighter"

  private def in_look(picture, **look) = Styled.new(Look.new(**look), picture)

  private def reel(picture) = ::Asobi::Reel.of(Rostrum::Asobi::Writer.art(picture))

  # The looks of the reel's scene, the outermost first, without their regions.
  private def looks(picture) = nodes(reel(picture).fetch("scene")).map { it.except("region") }

  private def nodes(node) = (node.first == "look") ? [node[1], *nodes(node.last)] : (node.last.is_a?(Array) ? nodes(node.last) : [])
end
