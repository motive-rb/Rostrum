# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "test_helper"

class AsobiFontTagsTest < Minitest::Test
  def test_svg_writes_a_weight_and_a_spacing_together = assert_match(/<text font-weight="700" letter-spacing="2" .*font-family="Menlo"/, text("a", font: "Menlo", weight: :bold, spacing: 2).to_svg)

  def test_the_tags_ride_in_the_fonts_names = assert_equal [["asobi-spacing-0.75", "asobi-weight-700", "system-ui"]], Asobi::Reel.of(text("a", font: "system-ui", weight: :bold, spacing: 0.75))["fonts"]

  def test_text_without_a_weight_or_a_spacing_is_unchanged
    refute_match(/font-weight|letter-spacing/, text("a").to_svg)
    assert_equal [["Menlo"]], Asobi::Reel.of(text("a", font: "Menlo"))["fonts"]
  end
end
