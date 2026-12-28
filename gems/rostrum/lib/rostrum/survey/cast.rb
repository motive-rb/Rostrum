# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Cast < Data.define(:shadow, :slant)
      REACH = 1.5

      def placed(stretch) = shadow.with(**offset, blur: blur * stretch)

      def box = Box.at(way) + smear.box

      def visible? = Ink.visible?(tint)

      private def smear = Disc.new(blur * REACH, slant)

      private def tint = shadow.color.faded(shadow.opacity)

      private def offset
        right, down = way.rect #: [Float, Float]
        { right:, down: }
      end

      private def way = slant.way(fall)

      private def fall = Complex(shadow.right, shadow.down)

      private def blur = shadow.blur
    end
  end
end
