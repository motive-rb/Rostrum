# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Ink < Data.define(:trace, :look)
      def self.visible?(paint) = paint.is_a?(Color) && paint.alpha.positive?

      def box = slant.flat? ? Box::NOWHERE : Box.union([filled, lined])

      private def filled = Ink.visible?(look.fill) ? contours.inside : Box::NOWHERE

      private def lined = lined? ? contours.box + nib : Box::NOWHERE

      private def lined? = Ink.visible?(look.stroke) && width.positive?

      private def nib = Disc.new(width / 2, slant).box

      private def width
        look.stroke_width #: Float
      end

      private def contours = Contours.of(trace)

      private def slant = trace.slant
    end
  end
end
