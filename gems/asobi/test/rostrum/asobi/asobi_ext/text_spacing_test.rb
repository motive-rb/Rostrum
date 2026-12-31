# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "test_helper"

class AsobiTextSpacingTest < Minitest::Test
  def test_svg_writes_a_spacing_as_an_attribute = assert_match(/<text letter-spacing="-0.5" /, text("a", spacing: -0.5).to_svg)

  def test_spacing_that_isnt_a_number_is_explained = assert_raises(TypeError) { text("a", spacing: "wide") }

  def test_the_player_reads_the_spacing = assert_includes Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), "p.spacings[sh[3]]"
end
