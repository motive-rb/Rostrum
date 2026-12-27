# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rubocop/rake_task"
require_relative "lib/gate/alibi"
require_relative "lib/gate/licenses"

desc "Lint the shell scripts under bin/ and .githooks/"
task :shellcheck do
  scripts = Dir["bin/*", ".githooks/*"].select { File.open(it, &:readline).match?(/\A#!.*\b(ba)?sh\b/) }
  sh "shellcheck", *scripts
end

# The files git lists, tracked or not ignored, since the project's folder holds
# others too, such as the documentation site in tmp/.
project_files = -> { IO.popen(%w[git ls-files -z --cached --others --exclude-standard], &:read).split("\0") }

namespace :reuse do
  # The REUSE tool would start a process for each processor, and each loads the
  # tool anew, which takes longer than the files do, most of all on Windows.
  # When it finds a problem, it runs again for the report that is meant for a
  # person. It passes over an empty file, in which there is nothing to license.
  desc "Fail when a file doesn't state its copyright and license, or the REUSE tool passes over it"
  task :lint do
    lint = %w[reuse --no-multiprocessing lint]
    report = IO.popen([*lint, "--json"], &:read)
    sh(*lint) unless $?.success?
    unread = Gate::Licenses.new(report).unread(project_files.call.select { File.size?(it) })
    abort "The REUSE tool passed over #{unread.join(', ')}" unless unread.empty?
  end
end

# A cop that raises RuboCop::Warning, as one with a setting it can't read
# does, stops checking that code, and RuboCop counts it only as a warning and
# exits 0. --raise-cop-error makes that, and every other error inside a cop,
# end the run with status 2.
#
# RuboCop reads every file under the project's folder, ignored ones too, so the
# task passes it the files git lists, and --only-recognized-file-types keeps
# those RuboCop reads as Ruby.
RuboCop::RakeTask.new do |task|
  task.options = %w[--raise-cop-error --only-recognized-file-types]
  task.patterns = project_files.call
end

# A doc comment in a package's lib/ belongs on its declaration in sig/. To
# Conveyance, each package's folder is a separate project, and the flags say all
# that a settings file would, so a gem added to gems/ is checked too. RDoc reads
# each comment in a signature file as Markdown.
desc "Fail when a doc comment is above a definition in a package's lib/"
task :conveyance do
  PACKAGES.each { sh "conveyance", "check", "rdoc", "--as=markdown", "-C", it.path }
end

# CrossLint lists the project's files with git, as RuboCop's task does, and
# fetches the shared plugins that .config/crosslint/config.kdl lists into a
# cache of the user's, outside the repository, the first time it needs them.
desc "Fail when a rule of .config/crosslint/config.kdl, such as a link in the Markdown leading nowhere, is broken"
task :crosslint do
  sh "crosslint", "check"
end

# Each file in .config/alibi/ bans one way to switch a check off, and holds an
# alibi for each place the project keeps; alibi fails at a place without one.
desc "Fail at each place in .config/alibi/'s bans that has no alibi"
task :alibi do
  abort "alibi failed" unless Gate::Alibi.new(File.expand_path("..", __dir__)).run
end
