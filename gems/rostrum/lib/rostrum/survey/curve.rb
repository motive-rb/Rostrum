# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Curve < Data.define(:points)
      def grow(region) = region.holds?(points) ? region : halves.reduce(region.to([middle])) { |grown, half| half.grow(grown) }

      def -(other)
        pairs = points.zip(other.points) #: Array[[Complex, Complex]]
        Curve.new(pairs.map { |now, before| now - before })
      end

      def ends = [points.first, points.last]

      private def halves = [points, points.reverse].map { Curve.new(Ways.half(it)) }

      private def middle = Ways.half(points).last
    end
  end
end
