# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "test_helper"

class AsobiTextWeightTest < Minitest::Test
  def test_svg_writes_a_weight_as_an_attribute
    assert_match(/<text font-weight="700" .*font-family="system-ui"/, text("a", font: "system-ui", weight: :bold).to_svg)
    assert_match(/<text font-weight="300" .*font-family="sans-serif"/, text("a", weight: 300).to_svg)
  end

  def test_a_weight_out_of_range_is_explained = [:heavy, 0, 1001, 1.5].each { |weight| assert_match(/1 to 1000/, assert_raises(ArgumentError) { text("a", weight:) }.message) }

  def test_the_player_reads_the_weight = assert_includes Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), "p.weights[sh[3]]"
end
