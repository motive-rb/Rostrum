# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Light < Data.define(:amounts)
      TRACE = 1e-5

      def self.of(color) = of_levels(color.red, color.green, color.blue)

      def self.of_levels(*levels) = new(Trio.of(levels.map { Levels.light(it) }))

      def color(alpha)
        red, green, blue = amounts.to_a.map { Levels.level(it) } #: [Integer, Integer, Integer]
        Color.new(red, green, blue, alpha)
      end

      def peak = amounts.max

      def full = peak.then { |most| Light.new(amounts.map { it / most }) }

      def as_bright?(other) = (peak - other.peak).abs < TRACE

      def shows? = amounts.to_a.all? { it.between?(-TRACE, 1.0 + TRACE) }

      def mix(other, amount) = Light.new(amounts.mix(other.amounts, amount))
    end
  end
end
