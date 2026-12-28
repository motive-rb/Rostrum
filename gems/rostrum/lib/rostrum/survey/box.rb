# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Box < Data.define(:sides)
      def +(other) = Box.new(beside(other).map(&:sum))

      def |(other) = Box.new(beside(other).map(&:max))

      def &(other) = Box.new(beside(other).map(&:min)).then { it.empty? ? NOWHERE : it }

      def beyond(other) = beside(other).map { |side, inner| side - inner }.max

      def empty? = !size.all?(&:positive?)

      def rect
        # Taken from 0, since -left would come out as -0.0 at the frame's edge.
        left, up, = sides
        width, height = size
        empty? ? nil : Rect.new(0.0 - left, 0.0 - up, width, height)
      end

      private def size
        left, up, right, down = sides
        [left + right, up + down]
      end

      private def beside(other)
        sides.zip(other.sides) #: Array[[Float, Float]]
      end
    end
  end
end
