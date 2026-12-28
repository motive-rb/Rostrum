# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Seen < Data.define(:cones)
      CONES = [[0.4122214708, 0.5363325363, 0.0514459929], [0.2119034982, 0.6806995451, 0.1073969566], [0.0883024619, 0.2817188376, 0.6299787005]].freeze
      AMOUNTS = [[4.0767416621, -3.3077115913, 0.2309699292], [-1.2684380046, 2.6097574011, -0.3413193965], [-0.0041960863, -0.7034186147, 1.7076147010]].freeze
      LIGHTNESS = [0.2104542553, 0.7936177850, -0.0040720468].freeze

      def self.of(light) = new(CONES.map { Root.of(Weights.sum(it, light.amounts), 3) })

      def self.of_color(color) = of(Light.of(color))

      def light = AMOUNTS.map { Weights.sum(it, cubes) }.then { Light.new(it) }

      def shown = light.shows? ? light : Search.new(self, gray).first(&:shows?)

      def mix(other, amount) = Seen.new(Weights.between(cones, other.cones, amount))

      private def gray = Seen.new([Weights.sum(LIGHTNESS, cones)] * 3)

      private def cubes = cones.map { it * it * it }
    end
  end
end
