# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Brush
      def initialize(pen, look)
        @pen = pen
        @look = look
      end

      def paint(inside)
        fill(inside) if @look.fills?
        stroke(inside.outlines) if @look.strokes?
      end

      private def fill(inside)
        color = @look.fill #: Rostrum::Color
        @pen.ink(color)
        @pen.fill(inside.marks)
      end

      private def stroke(outlines)
        color = @look.stroke #: Rostrum::Color
        width = @look.stroke_width #: Float
        @pen.ink(color)
        outlines.each { @pen.outline(it, width) }
      end
    end
  end
end
