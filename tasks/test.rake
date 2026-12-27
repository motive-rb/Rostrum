# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

namespace :test do
  PACKAGES.each do |package|
    desc "Run the tests of #{package.path}, which fail below 100% coverage of a file of its lib/"
    task(package.name) { sh Gem.ruby, "-w", "tasks/run_tests.rb", package.path }
  end
end

desc "Run the tests of every package, one after another"
task test: PACKAGES.map { "test:#{it.name}" }
