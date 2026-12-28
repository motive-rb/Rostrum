# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Light < Data.define(:amounts)
      LUMINANCE = Weights.sum(0.2126, 0.7152, 0.0722)
      TRACE = 1e-5

      def self.of(color) = of_levels(color.red, color.green, color.blue)

      def self.of_levels(*levels) = new(Trio.of(levels.map { Levels.light(it) }))

      def color(alpha)
        red, green, blue = amounts.to_a.map { Levels.level(it) } #: [Integer, Integer, Integer]
        Color.new(red, green, blue, alpha)
      end

      def lack = 1.0 - amounts.sum(LUMINANCE)

      def peak = amounts.to_a.max

      def cut = Light.new(amounts.map { it.clamp(0.0, 1.0) })

      def full = Light.new(amounts.map { it / peak })

      def shows? = amounts.to_a.all? { it.between?(-TRACE, 1.0 + TRACE) }

      def mix(other, amount) = Light.new(amounts.mix(other.amounts, amount))
    end
  end
end
