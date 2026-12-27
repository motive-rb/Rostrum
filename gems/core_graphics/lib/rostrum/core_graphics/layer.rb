# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Layer
      def initialize(canvas, painter, &drawing)
        @canvas = canvas
        @painter = painter
        @drawing = drawing
      end

      def draw(look)
        fade(look.opacity)
        look.effects.each { it.apply(self) }
        @drawing.call
      end

      def shadow(shadow) = wrap { Umbra.new(@canvas, shadow).cast }

      def clip(clip)
        drawing = @drawing
        wrap(-> { cut(drawing, clip.window) })
      end

      private def fade(opacity) = opacity && wrap { @canvas.alpha(opacity) }

      private def cut(drawing, window)
        drawing.call
        @canvas.layer(-> { @canvas.blend(:KCGBlendModeDestinationIn) }) { window.draw(@painter) }
      end

      private def wrap(drawing = @drawing, &setting) = @drawing = -> { @canvas.layer(setting, &drawing) }
    end
  end
end
