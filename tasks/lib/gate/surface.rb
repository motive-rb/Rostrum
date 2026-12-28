# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "code"
require_relative "declarations"

module Gate
  class Surface < Data.define(:home, :signatures)
    INSIDE = "sig/#{Signatures::INTERNAL}/".freeze

    def faults = exposed + unshown

    private def exposed = declarations.shown.flat_map { |path, names| hidden(names).map { "#{path}: #{it} is private, so its signature belongs under #{INSIDE}" } }

    private def hidden(names) = names.select { code.private?(it) }

    private def unshown = missing.map { "#{it} is public, and no signature outside #{INSIDE} declares it" }

    private def missing = code.own - declarations.promised

    private def code = Code.new(home:, tops: declarations.tops)

    private def declarations = Declarations.new(signatures)
  end
end
