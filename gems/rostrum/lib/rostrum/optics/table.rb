# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Table < Data.define(:first, :second, :third)
      def self.of(first, second, third) = Ractor.make_shareable(new(Weights.of(first), Weights.of(second), Weights.of(third)))

      def turn(trio) = Trio.new(trio.sum(first), trio.sum(second), trio.sum(third))
    end
  end
end
