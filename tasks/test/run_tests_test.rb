# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "fileutils"
require "rbconfig"
require "tmpdir"

# tasks/run_tests.rb fails a package whose tests leave any line, branch, or
# method of a file of its lib/ unrun. Each gap here is one among a thousand, so
# that a lowered minimum passes it, and a criterion that is turned off passes
# the gap that it alone counts. One run holds every gap, since each run starts
# a Ruby, which is slow on Windows.
class RunTestsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # Code that the test below runs whole, a thousand lines, branches, and
  # methods of it, so that each gap added to it is small.
  COVERED = <<~RUBY.freeze
    module Subject
    #{(1..1000).map { "  def self.method#{it}(flag) = (#{it} if flag)" }.join("\n")}

      def self.all(flag)
        total = 0
    #{(1..1000).map { "    total += method#{it}(flag).to_i" }.join("\n")}
        total
      end
  RUBY

  TEST = <<~RUBY
    require "subject"

    class SubjectTest < Minitest::Test
      def test_runs = [true, false].each { assert Subject.all(it) }
    end
  RUBY

  # A line, a branch, a method, and a file that no test runs or loads.
  GAPS = <<~RUBY
    def self.line
      yield
    rescue ArgumentError
      nil
    end
    line { 1 }

    def self.branch(flag)
      (1 if flag)
    end
    branch(true)

    def self.method = nil
  RUBY

  def test_passes_a_package_whose_tests_run_all_of_it = assert_predicate run_tests(COVERED), :success?

  def test_fails_at_each_gap_that_only_one_criterion_counts
    output = run_tests("#{COVERED}\n#{GAPS}", "unloaded.rb" => "def unloaded\n  nil\nend\n").output

    %w[Line Branch Method].each { assert_match(%r{^#{it} coverage by file .* below .* in lib/subject\.rb}, output) }
    assert_match(%r{^Line coverage by file .* in lib/unloaded\.rb}, output)
  end

  Result = Data.define(:output, :status) do
    def success? = status.success?
  end

  private def run_tests(subject, others = {})
    Dir.mktmpdir("gate-run-tests-") do |package|
      write(package, others.transform_keys { "lib/#{it}" }.merge("lib/subject.rb" => "#{subject}end\n", "test/subject_test.rb" => TEST))
      Result.new(*Open3.capture2e(RbConfig.ruby, File.join(ROOT, "tasks/run_tests.rb"), package, chdir: ROOT))
    end
  end

  private def write(package, files)
    files.each do |path, content|
      file = File.join(package, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, content)
    end
  end
end
