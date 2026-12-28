# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Face
      def initialize(typeface, font)
        @typeface = typeface
        @font = font
        @lota = typeface.font(font)
        @tracking = Tracking.new(@lota, font.spacing)
      end

      attr_reader :lota

      def width(text) = @tracking.width(text)

      def metrics = @metrics ||= Rostrum::Metrics.new(ascent: @lota.ascent.to_f, descent: -@lota.descent.to_f, cap_height: capital_height)

      def corner(text, middle) = middle - Way.new(width(text) / 2.0, rise)

      def write(graphics, text, corner)
        top = corner.down
        @tracking.letters(text, corner.across).each { |letters, at| graphics.print(letters, @lota, at, top) }
      end

      private def rise = (@lota.ascent - @lota.descent) / 2.0

      private def capital_height = capital.bearing.last / @lota.dpi_scale

      private def capital = @typeface.rasterizer(@font, @lota).glyph_data("H")
    end
    private_constant :Face
  end
end
