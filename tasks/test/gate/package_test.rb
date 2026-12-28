# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/package"

class PackageTest < Minitest::Test
  def test_the_tooling_is_the_only_package_while_gems_is_empty = in_folder do |root|
    FileUtils.mkdir_p(File.join(root, "gems"))

    assert_equal [Gate::Package.new(root:, path: "tasks")], Gate::Package.all(root)
  end

  def test_each_gem_follows_the_tooling_in_order_of_name = in_folder do |root|
    write(root, "gems/projector/projector.gemspec", "gems/lota/lota.gemspec", "gems/README.md")

    assert_equal %w[tasks gems/lota gems/projector], Gate::Package.all(root).map(&:path)
  end

  def test_a_package_is_named_for_its_folder = assert_equal "core_graphics", Gate::Package.new(root: ".", path: "gems/core_graphics").name

  def test_a_package_keeps_code_and_signatures_in_folders_of_its_own
    package = Gate::Package.new(root: ".", path: "gems/lota")

    assert_equal ["gems/lota/lib", "gems/lota/sig"], [package.lib, package.sig]
  end

  def test_the_code_is_every_ruby_file_under_lib_in_order = in_folder do |root|
    write(root, "gems/lota/lib/rostrum/lota/tone.rb", "gems/lota/lib/rostrum/lota.rb", "gems/lota/lib/rostrum/lota.rbs")

    assert_equal ["gems/lota/lib/rostrum/lota.rb", "gems/lota/lib/rostrum/lota/tone.rb"], lota(root).lib_files
  end

  def test_rdoc_reads_the_folders_of_code_and_signatures_that_exist = in_folder do |root|
    write(root, "gems/lota/sig/rostrum/lota.rbs")

    assert_equal ["gems/lota/sig"], lota(root).documented
  end

  def test_a_package_without_code_or_signatures_has_nothing_to_document = in_folder do |root|
    FileUtils.mkdir_p(File.join(root, "gems/lota"))

    assert_empty lota(root).documented
  end

  def test_rdoc_reads_the_public_signatures_alone_where_some_are_private = in_folder do |root|
    write(root, "gems/lota/lib/rostrum/lota.rb", "gems/lota/sig/rostrum/lota.rbs", "gems/lota/sig/_internal/rostrum/lota.rbs")

    assert_equal ["gems/lota/sig/rostrum/lota.rbs"], lota(root).documented
  end

  def test_a_package_knows_what_its_signatures_name_besides_themselves = in_folder { |root| assert_equal ["gems/lota/sig"], lota(root).dependencies.signatures }

  private def lota(root) = Gate::Package.new(root:, path: "gems/lota")

  private def write(root, *paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), "")
    end
  end

  private def in_folder(&) = Dir.mktmpdir("gate-package-", &)
end
