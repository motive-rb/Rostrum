# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "json"
require "open3"
require "test_helper"

class AsobiTextSpacingTest < Minitest::Test
  STAND_IN = File.read(File.expand_path("../../../stand_in/canvas.js", __dir__))

  def test_svg_writes_a_spacing_as_an_attribute = assert_match(/<text letter-spacing="-0.5" /, text("a", spacing: -0.5).to_svg)

  def test_spacing_that_isnt_a_number_is_explained = assert_raises(TypeError) { text("a", spacing: "wide") }

  def test_the_player_reads_the_spacing = assert_includes Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), "p.spacings[sh[3]]"

  # Four letters 10 wide, each with 3 after it, and 2 pixels of room on each side.
  def test_words_that_move_are_drawn_on_a_layer_as_wide_as_they_are_spaced
    script = "#{STAND_IN}\n#{Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last)}\nconsole.log(JSON.stringify(draw(#{JSON.generate(Asobi::Reel.of(text('abcd', size: 10, spacing: 3).drift(right: 50), paper: [400, 300]))}, 400, 300)))"
    layer = JSON.parse(Open3.capture2("node", "-", stdin_data: script).first).find { |call| call[1] == "clip" }

    assert_equal 56, layer[2].first[2]
  end
end
