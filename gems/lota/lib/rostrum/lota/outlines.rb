# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Outlines
      STEPS = 16

      def self.of(path) = new(path.commands).to_a

      def initialize(commands)
        @outlines = []
        commands.each { go(*it) }
      end

      def to_a = @outlines

      def move(point) = @outlines << Outline.from(point)

      def line(point) = add([point])

      def cubic(*controls) = add(Curve.new(going.finish, controls).points)

      def close = @outlines[-1] = last.with(closed: true)

      private def go(name, *numbers) = public_send(name, *Way.each_of(numbers))

      private def add(points) = going.corners.concat(points)

      private def going
        move(last.start) if last.closed
        last
      end

      private def last = @outlines.last #: Outline
    end
  end
end
