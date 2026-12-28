# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Cast < Data.define(:shadow, :slant)
      DEVIATIONS = 3.0

      def self.under(matrix, shadow) = new(shadow, Slant.of(matrix))

      def reach = offset.length + spread

      def across = slant.right * deviation

      def along = slant.down * deviation

      def placing = Placing.tinted(color, offset)

      private def color = shadow.color.faded(shadow.opacity)

      private def spread = DEVIATIONS * deviation * slant.length

      private def deviation = shadow.blur / 2.0

      private def offset = slant.toward(shadow.right, shadow.down)
    end
    private_constant :Cast
  end
end
