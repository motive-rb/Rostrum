# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "gate/licenses"

class LicensesTest < Minitest::Test
  def test_lists_each_file_that_the_tool_passed_over = assert_equal %w[lib/LICENSE.rb], licenses("lib/a.rb").unread(%w[lib/LICENSE.rb lib/a.rb])

  def test_lists_none_where_the_tool_read_every_file = assert_empty licenses("lib/a.rb", "bin/setup").unread(%w[bin/setup lib/a.rb])

  def test_leaves_out_the_licenses_texts_and_the_tools_settings = assert_empty licenses.unread(%w[LICENSES/MIT.txt REUSE.toml gems/asobi/LICENSE-MIT-0.txt gems/asobi/LICENSE.txt])

  def test_lists_a_file_of_those_names_elsewhere = assert_equal %w[gems/asobi/LICENSE.rb gems/asobi/lib/LICENSE.txt tasks/LICENSES/a.rb tasks/REUSE.toml], licenses.unread(%w[gems/asobi/LICENSE.rb gems/asobi/lib/LICENSE.txt tasks/LICENSES/a.rb tasks/REUSE.toml])

  private def licenses(*read) = Gate::Licenses.new(JSON.generate(files: read.map { { path: it } }))
end
