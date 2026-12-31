# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require "test_helper"

class AsobiEditsTest < Minitest::Test
  EDITS = Rostrum::Asobi.const_get(:Edits)
  SCRIPT = EDITS.const_get(:Script)

  def test_an_edit_applies_at_its_one_place = assert_equal "let b = 2;", SCRIPT.new("x.js", "let a = 2;").edit("a", "b").text

  def test_an_edit_whose_place_moved_is_refused
    error = assert_raises(Rostrum::Asobi::Moved) { SCRIPT.new("x.js", "a; a;").edit("a", "b") }

    assert_equal "rostrum-asobi draws with asobi 0.5.3's player, and can't with that of asobi #{Asobi::VERSION}, whose x.js differs at a", error.message
  end

  def test_a_player_that_an_option_of_text_doesnt_know_is_refused_too
    error = assert_raises(Rostrum::Asobi::Moved) { Dir.mktmpdir { |folder| Asobi::Reel.inline_js(File.join(folder, "paint.js").tap { File.write(it, "") }) } }

    assert_equal "rostrum-asobi draws with asobi 0.5.3's player, and can't with that of asobi #{Asobi::VERSION}, whose paint.js differs at p.parts = []; p.tables = [];", error.message
  end

  def test_a_script_nobody_edits_is_as_asobi_wrote_it = assert_equal File.read(Asobi::Live::WEB_FILES.fetch("/web/flat.js").first), Asobi::Reel.inline_js(Asobi::Live::WEB_FILES.fetch("/web/flat.js").first)

  def test_the_live_view_serves_the_edited_player
    body = serve("/web/paint.js")

    assert_includes body, "function goes() { return true; }"
    assert_includes body, "200 OK"
  end

  def test_the_live_view_serves_its_other_files_as_asobi_does = assert_includes serve("/web/flat.css"), "text/css"

  private def serve(address)
    socket = StringIO.new
    Asobi::Live::Server.allocate.__send__(:web_file, socket, address)
    socket.string
  end
end
