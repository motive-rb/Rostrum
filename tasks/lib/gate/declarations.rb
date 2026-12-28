# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "declaration"
require_relative "signatures"

module Gate
  class Declarations < Data.define(:signatures)
    def shown = all.reject { |path, _| path.include?("/#{Signatures::INTERNAL}/") }

    def promised = shown.values.flatten

    def tops = names.grep_v(/::/).map(&:to_sym).uniq

    private def names = all.values.flatten

    private def all = signatures.to_h { |path, source| [path, Declaration.in(source)] }
  end
end
