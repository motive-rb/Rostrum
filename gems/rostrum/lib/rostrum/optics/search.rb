# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Search < Data.define(:from, :to)
      PARTS = 65_536

      def first = at((0...PARTS).bsearch { yield at(it) } || PARTS)

      private def at(part) = from.mix(to, part.fdiv(PARTS)).light
    end
  end
end
