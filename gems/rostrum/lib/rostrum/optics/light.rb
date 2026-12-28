# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Light < Data.define(:amounts)
      LUMINANCE = [0.2126, 0.7152, 0.0722].freeze
      TRACE = 1e-5

      def self.of(color) = new([color.red, color.green, color.blue].map { Levels.light(it) })

      def color(alpha)
        red, green, blue = amounts.map { Levels.level(it) } #: [Integer, Integer, Integer]
        Color.new(red, green, blue, alpha)
      end

      def lack = 1.0 - Weights.sum(LUMINANCE, amounts)

      def peak = amounts.max

      def cut = Light.new(amounts.map { it.clamp(0.0, 1.0) })

      def full = Light.new(amounts.map { it / peak })

      def shows? = amounts.all? { it.between?(-TRACE, 1.0 + TRACE) }

      def mix(other, amount) = Light.new(Weights.between(amounts, other.amounts, amount))
    end
  end
end
