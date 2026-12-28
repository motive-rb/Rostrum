# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Side < Data.define(:from, :to)
      def self.along(corners)
        pairs = corners.each_cons(2).to_a #: Array[[Way, Way]]
        pairs.map { |from, to| new(from, to) }
      end
    end
  end
end
