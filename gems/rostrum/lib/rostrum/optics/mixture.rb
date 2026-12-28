# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Mixture < Data.define(:one, :other, :amount)
      COLOR = Ractor.make_shareable(Slot.one_of("a Rostrum::Color", Color))
      WAY = Ractor.make_shareable(Slot.one_of(":seen or :light", :seen, :light))

      def self.of(color, other, amount) = new(color, COLOR.keep(other) { "Color's mix" }, Slot.finite.keep(amount) { "Color's mix" }.clamp(0.0, 1.0))

      def color(way) = public_send(WAY.keep(way) { "Color's mix, as:," }).color(opacity.mixed)

      def seen = between(Seen.of_color(one), Seen.of_color(other)).shown

      def light = between(Light.of(one), Light.of(other))

      private def between(from, to) = from.mix(to, opacity.share)

      private def opacity = Opacity.new(one.alpha, other.alpha, amount)
    end
  end
end
