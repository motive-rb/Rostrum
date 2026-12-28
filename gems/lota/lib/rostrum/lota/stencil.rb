# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Stencil
      MARKED = [:zero, :notequal, 0].freeze #: Array[Symbol | Integer]
      QUADRILATERAL = 8

      def self.simple?(polygons) = polygons.one? && polygons.first.size <= QUADRILATERAL

      def initialize(graphics)
        @graphics = graphics
        @buffers = {}
      end

      def under(canvas)
        @graphics.set_canvas(canvas, depthstencil: buffer(canvas.width, canvas.height))
        @graphics.clear
      end

      def paint(marks)
        polygons = marks.values.flatten(1)
        painting = -> { draw(polygons) }
        Stencil.simple?(polygons) ? painting.call : through(marks, &painting)
      end

      private def buffer(width, height) = @buffers[[width, height]] ||= @graphics.const_get(:Canvas).new(width, height, msaa: Sheet::SAMPLES, format: :stencil8)

      private def through(marks)
        @graphics.push(:all)
        mark(marks)
        @graphics.color_mask = [true] * 4
        @graphics.stencil_state = MARKED
        yield
      ensure
        @graphics.pop
      end

      private def mark(marks)
        @graphics.color_mask = [false] * 4
        marks.each do |action, polygons|
          @graphics.stencil_state = [action, :always, 1]
          draw(polygons)
        end
      end

      private def draw(polygons) = polygons.each { @graphics.polygon(:fill, it) }
    end
    private_constant :Stencil
  end
end
