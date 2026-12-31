# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "fileutils"
require "json"
require "open3"
require "test_helper"

# Each option of the text word that asobi_ext/ adds works in a copy of its files
# alone, in a Ruby that loads nothing else of rostrum's or rostrum-asobi's.
class AsobiExtAloneTest < Minitest::Test
  FOLDER = File.expand_path("../../../../lib/rostrum/asobi/asobi_ext", __dir__)
  FILES = Dir[File.join(FOLDER, "*.rb")].freeze
  STAND_IN = File.read(File.expand_path("../../../stand_in/canvas.js", __dir__))

  # Loads the file it is given, and tells what its option does and what was loaded.
  SCRIPT = <<~'RUBY'
    require "json"
    file, taken, refused = ARGV
    require file
    message = ->(option) { text("a", option => []) && nil rescue "#{$!.class}: #{$!.message}" }
    words = text("a", font: "Menlo", taken.to_sym => 300)
    puts JSON.generate({
      svg: words.to_svg, reel: Asobi::Reel.of(words), taken: message.(taken.to_sym), refused: message.(refused.to_sym),
      player: Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last), loaded: $LOADED_FEATURES.grep(%r{/lib/rostrum[/.]}),
    }, ascii_only: true)
  RUBY

  def test_the_weight_works_without_the_spacing
    alone = alone("weight", without: "spacing")

    assert_match(/<text font-weight="300" .*font-family="Menlo"/, alone.fetch("svg"))
    assert_match(/\AArgumentError: .*1 to 1000/, alone.fetch("taken"))
    assert_match(/unknown keyword: :spacing/, alone.fetch("refused"))
    assert_match(/\A300 16px /, drawn(alone, "font").last)
    assert_empty drawn(alone, "letterSpacing")
  end

  def test_the_spacing_works_without_the_weight
    alone = alone("spacing", without: "weight")

    assert_match(/<text letter-spacing="300" .*font-family="Menlo"/, alone.fetch("svg"))
    assert_match(/\ATypeError: .*spacing: 2/, alone.fetch("taken"))
    assert_match(/unknown keyword: :weight/, alone.fetch("refused"))
    assert_equal "300px", drawn(alone, "letterSpacing").last
    assert_match(/\A16px /, drawn(alone, "font").last)
  end

  def test_every_file_is_under_mit_0 = FILES.each { assert_match(/License-Identifier: MIT-0$/, File.read(it), it) }

  private def alone(option, without:)
    Dir.mktmpdir do |folder|
      FileUtils.cp(FILES.reject { it.end_with?("/text_#{without}.rb") }, folder)
      told, errors, status = Open3.capture3(Gem.ruby, "-", File.join(folder, "text_#{option}.rb"), option, without, stdin_data: SCRIPT)

      assert_predicate status, :success?, errors
      JSON.parse(told).tap { assert_empty it.fetch("loaded") }
    end
  end

  # What the player sets +name+ to, on every canvas, as it draws the words.
  private def drawn(alone, name)
    script = "#{STAND_IN}\n#{alone.fetch('player')}\nconsole.log(JSON.stringify(draw(#{JSON.generate(alone.fetch('reel'))}, 400, 300)))"
    calls = JSON.parse(Open3.capture2("node", "-", stdin_data: script).first)
    calls.select { it[1] == name }.map(&:last)
  end
end
