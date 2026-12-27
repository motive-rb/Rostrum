# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Builds the documentation site in tmp/site/ (mise run site): the docs of each
# gem, in a folder named for it, and a front page that links them. RDoculous
# builds a gem's docs from the last commit, and from each release's tag, when it
# runs in the gem's folder and the folder has settings
# (.config/rdoculous/config.kdl).

require "erb"
require "fileutils"

SITE = File.expand_path("../tmp/site", __dir__)
FileUtils.rm_rf(SITE)

gems = Dir.glob(File.expand_path("../gems/*/*.gemspec", __dir__)).map { Gem::Specification.load(it) }.sort_by(&:name)
gems.each { system("rdoculous", "build", "--output", File.join(SITE, it.name), chdir: File.dirname(it.loaded_from), exception: true) }

# The front page has the look of RDoculous's theme, from the copy of the theme's
# files that each gem's docs have.
theme = %w[front-scheme.js folio.css].map { "#{gems.first.name}/theme/#{it}" }
missing = theme.reject { File.exist?(File.join(SITE, it)) }
abort "RDoculous's theme has no #{missing.join(' or ')}, which the front page needs" unless missing.empty?

File.write(File.join(SITE, "index.html"), ERB.new(<<~HTML, trim_mode: "-").result_with_hash(gems:, script: theme.first, style_sheet: theme.last))
  <!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Rostrum documentation</title>
  <script src="<%= script %>"></script>
  <link rel="stylesheet" href="<%= style_sheet %>">
  </head>
  <body class="rdoculous-front-page">
  <main>
  <h1>Rostrum documentation</h1>
  <p>Rostrum is a set of Ruby gems that make films from code.</p>
  <ul>
  <%- gems.each do |gem| -%>
  <li><a href="<%= gem.name %>/index.html"><%= gem.name %></a><br><%= ERB::Util.h(gem.summary) %></li>
  <%- end -%>
  </ul>
  </main>
  </body>
  </html>
HTML
