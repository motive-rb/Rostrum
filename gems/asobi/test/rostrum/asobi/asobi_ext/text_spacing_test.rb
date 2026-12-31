# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "json"
require "open3"
require "stringio"
require "test_helper"

class AsobiTextSpacingTest < Minitest::Test
  STAND_IN = File.read(File.expand_path("../../../stand_in/canvas.js", __dir__))

  def test_svg_writes_a_spacing_as_an_attribute = assert_match(/<text letter-spacing="-0.5" /, text("a", spacing: -0.5).to_svg)

  def test_spacing_that_isnt_a_number_is_explained = assert_raises(TypeError) { text("a", spacing: "wide") }

  def test_the_player_reads_the_spacing = assert_includes Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), "p.spacings[sh[3]]"

  # Four letters 10 wide, each with 3 after it, and 2 pixels of room on each side.
  def test_words_that_move_are_drawn_on_a_layer_as_wide_as_they_are_spaced = assert_equal 56, layer(text("abcd", size: 10, spacing: 3).drift(right: 50))

  # Four letters 10 wide, each with 40 after it.
  def test_words_that_are_spaced_far_apart_are_whole_in_a_layer = assert_operator layer(text("abcd", size: 10, spacing: 40).blended(:multiply)), :>=, 200

  # How wide the first layer is that the player draws +art+ on.
  private def layer(art)
    script = "#{STAND_IN}\n#{Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last)}\nconsole.log(JSON.stringify(draw(#{JSON.generate(Asobi::Reel.of(art, paper: [400, 300]))}, 400, 300)))"
    JSON.parse(Open3.capture2("node", "-", stdin_data: script).first).find { |call| call[1] == "clip" }[2].first[2]
  end

  def test_text_without_a_spacing_is_unchanged
    refute_match(/letter-spacing/, text("a").to_svg)
    assert_equal text("a", font: "Menlo"), text("a", font: "Menlo", spacing: nil)
  end

  def test_the_live_view_serves_the_edited_player = assert_includes served("/web/paint.js"), Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last)

  def test_the_live_view_serves_its_other_files_as_asobi_does = assert_includes served("/web/flat.css"), "text/css"

  def test_a_player_without_a_passage_to_edit_is_refused_by_the_passage = assert_equal "p.parts = []; p.tables = [];", assert_raises(KeyError) { Asobi.const_get(:TextSpacing).edit("") }.key

  # Calls this file's part of the live view, however many others are before it.
  private def served(address)
    socket = StringIO.new
    Asobi.const_get(:TextSpacing)::Serve.instance_method(:web_file).bind_call(Asobi::Live::Server.allocate, socket, address)
    socket.string.dup.force_encoding("UTF-8")
  end
end
