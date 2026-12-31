# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require "test_helper"

class AsobiTextWeightTest < Minitest::Test
  def test_svg_writes_a_weight_as_an_attribute
    assert_match(/<text font-weight="700" .*font-family="system-ui"/, text("a", font: "system-ui", weight: :bold).to_svg)
    assert_match(/<text font-weight="300" .*font-family="sans-serif"/, text("a", weight: 300).to_svg)
  end

  def test_a_weight_out_of_range_is_explained = [:heavy, 0, 1001, 1.5].each { |weight| assert_match(/1 to 1000/, assert_raises(ArgumentError) { text("a", weight:) }.message) }

  def test_the_player_reads_the_weight = assert_includes Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), "p.weights[sh[3]]"

  def test_text_without_a_weight_is_unchanged
    refute_match(/font-weight/, text("a").to_svg)
    assert_equal text("a", font: "Menlo"), text("a", font: "Menlo", weight: nil)
  end

  def test_the_live_view_serves_the_edited_player = assert_includes served("/web/paint.js"), Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last)

  def test_the_live_view_serves_its_other_files_as_asobi_does = assert_includes served("/web/flat.css"), "text/css"

  def test_a_player_without_a_passage_to_edit_is_refused_by_the_passage = assert_equal "  p.families = reel.fonts.map((names) => names.map(", assert_raises(KeyError) { Asobi.const_get(:TextWeight).edit("") }.key

  # Calls this file's part of the live view, however many others are before it.
  private def served(address)
    socket = StringIO.new
    Asobi.const_get(:TextWeight)::Serve.instance_method(:web_file).bind_call(Asobi::Live::Server.allocate, socket, address)
    socket.string.dup.force_encoding("UTF-8")
  end
end
