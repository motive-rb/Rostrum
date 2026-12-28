# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Glare < Data.define(:light, :lack)
      WHITE = Seen.new([1.0] * 3)

      def self.of(light) = new(light, light.cut.lack / [1.0, light.peak].max)

      def self.handed(**amounts) = of(Light.new(amounts.map { |name, amount| amount(name, amount) }))

      def self.amount(name, given) = Slot.finite.keep(given) { "Color.of_light's #{name}" }.clamp(0.0..)

      def shown = (light.peak > 1.0) ? eased.full : light

      private def eased = whiter.first { white_enough?(it.full) }

      private def whiter = Search.new(Seen.of(light.full), WHITE)

      private def white_enough?(light) = light.lack <= lack
    end
  end
end
