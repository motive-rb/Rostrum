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

      def paint(outlines, rule)
        fill(Inside.new(outlines, rule)) if @look.fills?
        stroke(outlines) if @look.strokes?
      end

      private def fill(inside)
        color = @look.fill #: Rostrum::Color
        @pen.ink(color)
        @pen.paint(inside.marks)
      end

      private def stroke(outlines)
        color = @look.stroke #: Rostrum::Color
        @pen.ink(color)
        @pen.paint(line(outlines).marks)
      end

      private def line(outlines)
        width = @look.stroke_width #: Float
        Line.new(outlines, width, @pen.fineness)
      end
    end
    private_constant :Brush
  end
end
