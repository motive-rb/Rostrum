# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"

# The gemspecs say which Ruby is the oldest that the gems work on, and each
# check that goes by a version of Ruby goes by that one.
class OldestRubyTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  MISE = File.read(File.join(ROOT, "mise.toml")).freeze

  def test_rubocop_reads_the_code_as_the_oldest_ruby_does = assert_equal [YAML.safe_load_file(File.join(ROOT, ".rubocop.yml")).dig("AllCops", "TargetRubyVersion")], oldest

  def test_the_gems_tests_run_on_the_oldest_ruby = assert_equal [MISE[/^tools\.ruby = "(\d+\.\d+)\./, 1]], oldest

  def test_every_gems_tests_run_there = assert_equal Dir.glob("gems/*", base: ROOT).sort, MISE.scan(%r{"bundle exec ruby -w tasks/run_tests\.rb (gems/\w+)"}).flatten

  # The oldest Ruby that each gemspec allows, each version once.
  private def oldest = Dir.glob(File.join(ROOT, "gems/*/*.gemspec")).map { Gem::Specification.load(it).required_ruby_version.requirements.first.last.segments.first(2).join(".") }.uniq
end
