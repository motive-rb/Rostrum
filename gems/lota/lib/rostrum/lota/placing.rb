# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Placing < Data.define(:color, :offset)
      def self.faded(opacity) = new([opacity] * 4, Way.new(0.0, 0.0))

      def self.tinted(color, offset) = new(multiplied(color.fractions), offset)

      def self.multiplied(fractions)
        red, green, blue, alpha = fractions
        [red, green, blue, 1.0].map { it * alpha }
      end

      WHOLE = Ractor.make_shareable(faded(1.0))

      def from(corner) = offset.to_a.map { it + corner }
    end
    private_constant :Placing
  end
end
