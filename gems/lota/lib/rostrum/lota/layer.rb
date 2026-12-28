# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Layer
      def initialize(studio, painter, &drawing)
        @studio = studio
        @painter = painter
        @drawing = drawing
      end

      def draw(look)
        look.apply(self)
        @drawing.call
      end

      def fade(opacity) = wrap { |drawing| cel(drawing) { it.over(opacity) } }

      def shadow(shadow) = wrap { Umbra.new(@studio, shadow).under(it) }

      def clip(clip) = wrap { |drawing| cel(-> { cut(drawing, clip.window) }, &:over) }

      def blend(mode) = wrap { |drawing| cel(drawing) { it.blend(mode) } }

      private def cut(drawing, window)
        drawing.call
        cel(-> { window.draw(@painter) }, &:window)
      end

      private def cel(drawing, &) = @studio.easel.cel(drawing, &)

      private def wrap
        drawing = @drawing
        @drawing = -> { yield drawing }
      end
    end
    private_constant :Layer
  end
end
