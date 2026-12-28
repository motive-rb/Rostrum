# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Sheet
      SAMPLES = 8

      def self.canvas(graphics, stage, margin = 0)
        width, height = Sheet.size(stage, margin * 2)
        graphics.const_get(:Canvas).new(width, height, msaa: SAMPLES)
      end

      def self.size(stage, wider) = [stage.width + wider, stage.height + wider]

      def initialize(lota, stage, typeface)
        @stage = stage
        @studio = Studio.of(lota, stage, typeface)
        @canvas = Sheet.canvas(graphics, stage)
      end

      def shot(picture)
        draw(Rostrum::Group.new(pictures: [@stage.backdrop, picture]))
        @stage.frame(:rgba, graphics.readback_texture(@canvas).string)
      end

      private def draw(picture) = @studio.pictures.turn { @studio.pen.on(@canvas) { picture.draw(Painter.new(@studio)) } }

      private def graphics = @studio.pen.graphics
    end
    private_constant :Sheet
  end
end
