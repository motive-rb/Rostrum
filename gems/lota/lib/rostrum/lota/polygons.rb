# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Polygons
      STEPS = 16

      def self.corners(shape)
        left = shape.x
        top = shape.y
        right = left + shape.width
        bottom = top + shape.height
        Way.each_of([left, top, right, top, right, bottom, left, bottom])
      end

      def self.points(command)
        numbers = command.drop(1) #: Array[Float]
        Way.each_of(numbers)
      end

      def self.of(path) = new(path.commands).to_a

      def initialize(commands)
        @outlines = []
        commands.each { public_send(it.first, it) }
      end

      def to_a = @outlines.reject { it.size < 3 }

      def move(command) = @outlines << Polygons.points(command)

      def line(command) = add(Polygons.points(command))

      def cubic(command) = add(Curve.new(start, Polygons.points(command)).points)

      def close(_command) = nil

      private def add(points) = @outlines.last.concat(points)

      private def start = @outlines.last.last #: Way
    end
  end
end
