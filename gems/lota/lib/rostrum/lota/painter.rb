# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Painter
      def initialize(studio, look = Rostrum::Look::AROUND)
        @studio = studio
        @look = look
      end

      def rect(rect) = shape(Polygons.corners(rect))

      def path(path) = Polygons.of(path).each { shape(it) }

      def words(words) = @studio.words(words).write(@look)

      def image(image)
        pen = @studio.pen
        pen.ink(Rostrum::Color.new(red: 255, green: 255, blue: 255))
        @studio.pictures.plate(image).draw(pen.graphics)
      end

      def placed(placed) = @studio.pen.transforms.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = within(styled)

      def group(group) = within(group)

      private def within(arrangement)
        look = arrangement.look
        layer(arrangement.pictures, wearing(look.inside(@look))).draw(look)
      end

      private def layer(pictures, painter) = Layer.new(@studio, wearing(Rostrum::Look::AROUND)) { pictures.each { it.draw(painter) } }

      private def wearing(look) = Painter.new(@studio, look)

      private def shape(points) = Brush.new(@studio.pen, @look).paint(points)
    end
  end
end
