# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Painter
      def initialize(canvas, type, look = Rostrum::Look::AROUND)
        @canvas = canvas
        @type = type
        @look = look
      end

      def rect(rect) = shape(:nonzero) { @canvas.add_rect(rect) }

      def path(path) = shape(path.fill_rule) { @canvas.add_path(path) }

      def words(words) = Line.new(@type, words, @canvas).write(@look)

      def image(image) = Picture.new(@canvas, image).draw

      def placed(placed) = @canvas.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = within(styled)

      def group(group) = within(group)

      def blended(arrangement) = within(arrangement)

      private def within(arrangement)
        look = arrangement.look
        layer(arrangement.pictures, look.inside(@look)).draw(look)
      end

      private def layer(pictures, look) = Layer.new(@canvas, wearing(Rostrum::Look::AROUND)) { draw(pictures, wearing(look)) }

      private def draw(pictures, painter) = pictures.each { it.draw(painter) }

      private def wearing(look) = Painter.new(@canvas, @type, look)

      private def shape(rule)
        @canvas.begin_path
        yield
        Brush.new(@canvas, @look).paint(rule)
      end
    end
  end
end
