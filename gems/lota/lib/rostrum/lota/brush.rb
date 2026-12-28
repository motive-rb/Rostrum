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

      def paint(corners)
        fill(corners) if @look.fills?
        stroke(corners) if @look.strokes?
      end

      private def fill(corners)
        color = @look.fill #: Rostrum::Color
        @pen.ink(color)
        @pen.fill(corners)
      end

      private def stroke(corners)
        color = @look.stroke #: Rostrum::Color
        width = @look.stroke_width #: Float
        @pen.ink(color)
        @pen.outline(corners, width)
      end
    end
  end
end
