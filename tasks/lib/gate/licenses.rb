# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"

module Gate
  class Licenses
    EXEMPT = %r{\A(?:gems/[^/]+/LICENSE(?:-[\w.-]+)?\.txt|LICENSES/.+|REUSE\.toml)\z}

    def initialize(report) = @read = JSON.parse(report).fetch("files").map { it.fetch("path") }

    def unread(files) = files.grep_v(EXEMPT) - @read
  end
end
