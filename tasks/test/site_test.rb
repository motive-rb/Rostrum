# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# tasks/build_site.rb has RDoculous build a gem's docs from its folder. In a folder
# without settings, RDoculous builds the whole repository's docs and doesn't say
# so, and without the gem's tags, it finds no release.
class SiteTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_every_gem_has_docs_of_its_releases = Dir.glob("gems/*/*.gemspec", base: ROOT).each do |gemspec|
    name = File.basename(gemspec, ".gemspec")
    settings = File.read(File.join(ROOT, File.dirname(gemspec), ".config/rdoculous/config.kdl"))

    assert_includes settings, %(\nname "#{name}"\ntags "#{name}/v*"\n)
  end
end
