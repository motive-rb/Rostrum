# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Layer
      BLENDS = { multiply: :KCGBlendModeMultiply, add: :KCGBlendModePlusLighter }.freeze #: Hash[Rostrum::blend, :KCGBlendModeMultiply | :KCGBlendModePlusLighter]

      def initialize(canvas, painter, &drawing)
        @canvas = canvas
        @painter = painter
        @drawing = drawing
      end

      def draw(look)
        look.apply(self)
        @drawing.call
      end

      def fade(opacity) = wrap { @canvas.alpha(opacity) }

      def shadow(shadow) = wrap { Umbra.new(@canvas, shadow).cast }

      def clip(clip)
        drawing = @drawing
        wrap(-> { cut(drawing, clip.window) })
      end

      def blend(mode) = wrap { @canvas.blend(BLENDS.fetch(mode)) }

      private def cut(drawing, window)
        drawing.call
        @canvas.layer(-> { @canvas.blend(:KCGBlendModeDestinationIn) }) { window.draw(@painter) }
      end

      private def wrap(drawing = @drawing, &setting) = @drawing = -> { @canvas.layer(setting, &drawing) }
    end
    private_constant :Layer
  end
end
