# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Curve < Data.define(:points)
      HAIR = 1e-9

      def grow(box) = beyond?(box) ? halves.reduce(box | middle) { |grown, half| half.grow(grown) } : box

      def ends = [points.first, points.last]

      private def halves = [points, points.reverse].map { Curve.new(Ways.half(it)) }

      private def middle = Box.at(Ways.half(points).last)

      private def beyond?(box) = Box.around(points).beyond(box) > hair

      private def hair = HAIR * Ways.longest(points).abs
    end
  end
end
