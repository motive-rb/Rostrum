# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "fileutils"
require "json"
require "open3"
require "test_helper"

# Each file of asobi_ext/ works by itself: copied into an empty folder, in a Ruby that
# can load asobi and Ruby's library, and no other gem.
class AsobiExtAloneTest < Minitest::Test
  FOLDER = File.expand_path("../../../../lib/rostrum/asobi/asobi_ext", __dir__)
  FILES = Dir[File.join(FOLDER, "*")].to_h { [File.basename(it), File.read(it)] }.freeze
  ASOBI = Gem.loaded_specs.fetch("asobi").full_require_paths.first
  STAND_IN = File.read(File.expand_path("../../../stand_in/canvas.js", __dir__))

  # Loads the files it is given, and loads each again, as asobi's live view does at
  # every save of a sketch. Then it tells what the text word and the pages do.
  SCRIPT = <<~'RUBY'
    options, *files = ARGV
    files.each { require "./#{it}" }
    files.each { load "./#{it}" }
    require "json"
    require "stringio"
    require "tmpdir"
    error = ->(&work) { work.call && nil rescue "#{$!.class}: #{$!.message}" }
    words = text("a", font: "Menlo", **JSON.parse(options, symbolize_names: true))
    live = StringIO.new
    Asobi::Live::Server.allocate.__send__(:web_file, live, "/web/paint.js")
    puts JSON.generate({
      svg: words.to_svg, reel: Asobi::Reel.of(words), player: Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), live: live.string,
      weight: error.() { text("a", weight: []) }, spacing: error.() { text("a", spacing: []) },
      moved: error.() { Dir.mktmpdir { |folder| Asobi::Reel.inline_js(File.join(folder, "paint.js").tap { File.write(it, "") }) } },
    }, ascii_only: true)
  RUBY

  def test_the_weight_works_alone
    alone = ran({ weight: 300 }, "text_weight.rb")

    assert_match(/<text font-weight="300" .*font-family="Menlo"/, alone.fetch("svg"))
    assert_match(/\AArgumentError: .*1 to 1000/, alone.fetch("weight"))
    assert_match(/unknown keyword: :spacing/, alone.fetch("spacing"))
    assert_match(/\AKeyError: Asobi::TextWeight .*p\.families = /, alone.fetch("moved"))
    assert_match(/\A300 16px /, drawn(alone, "font").last)
    assert_empty drawn(alone, "letterSpacing")
  end

  def test_the_spacing_works_alone
    alone = ran({ spacing: 2 }, "text_spacing.rb")

    assert_match(/<text letter-spacing="2" .*font-family="Menlo"/, alone.fetch("svg"))
    assert_match(/\ATypeError: .*spacing: 2/, alone.fetch("spacing"))
    assert_match(/unknown keyword: :weight/, alone.fetch("weight"))
    assert_match(/\AKeyError: Asobi::TextSpacing .*p\.parts = /, alone.fetch("moved"))
    assert_match(/\A16px /, drawn(alone, "font").last)
    assert_equal "2px", drawn(alone, "letterSpacing").last
  end

  def test_the_two_work_together_in_either_order = %w[text_weight.rb text_spacing.rb].permutation do |files|
    both = ran({ weight: 300, spacing: 2 }, *files)

    assert_match(/<text (?=.*font-weight="300")(?=.*letter-spacing="2").*font-family="Menlo"/, both.fetch("svg"))
    assert_match(/\A300 16px /, drawn(both, "font").last)
    assert_equal "2px", drawn(both, "letterSpacing").last
  end

  def test_the_folder_has_these_two_files_alone = assert_equal %w[text_spacing.rb text_weight.rb], FILES.keys.sort

  def test_every_file_is_under_mit_0_and_is_about_asobi_alone = FILES.each do |name, source|
    assert_match(/License-Identifier: MIT-0$/, source, name)
    refute_match(/rostrum/i, source, name)
  end

  # What the script tells of +files+, each of which has given asobi its option, with
  # words that have +options+.
  private def ran(options, *files)
    Dir.mktmpdir do |folder|
      files.each { File.write(File.join(folder, it), FILES.fetch(it)) }
      told, errors, status = Open3.capture3({ "RUBYOPT" => nil, "RUBYLIB" => nil }, Gem.ruby, "--disable=gems", "-I", ASOBI, "-", JSON.generate(options), *files, stdin_data: SCRIPT, chdir: folder)

      assert_predicate status, :success?, errors
      assert_empty errors
      JSON.parse(told).tap { assert_includes it.fetch("live"), it.fetch("player") }
    end
  end

  # What the player sets +name+ to, on every canvas, as it draws the words.
  private def drawn(told, name)
    script = "#{STAND_IN}\n#{told.fetch('player')}\nconsole.log(JSON.stringify(draw(#{JSON.generate(told.fetch('reel'))}, 400, 300)))"
    calls = JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
    calls.select { it[1] == name }.map(&:last)
  end
end
