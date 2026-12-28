# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Outlines
      def self.of(path, fineness) = new(path.commands, fineness).to_a

      def initialize(commands, fineness)
        @fineness = fineness
        @outlines = []
        commands.each { go(*it) }
      end

      def to_a = @outlines

      def move(point) = @outlines << Outline.from(point)

      def line(point) = add([point])

      def cubic(*controls) = curve(Curve.new(going.finish, controls))

      def close = @outlines[-1] = last.with(closed: true)

      private def go(name, *numbers) = public_send(name, *Way.each_of(numbers))

      private def curve(curve) = add(curve.points(@fineness.cubic(curve.bend)))

      private def add(points) = going.corners.concat(points)

      private def going
        move(last.start) if last.closed
        last
      end

      private def last = @outlines.last #: Outline
    end
    private_constant :Outlines
  end
end
