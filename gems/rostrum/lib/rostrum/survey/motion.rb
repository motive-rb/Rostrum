# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Motion < Data.define(:mark, :was)
      def distance = shown? ? ways.reduce(farthest_end) { |circle, way| way.grow(circle) }.radius : 0.0

      private def shown? = [mark, was].none? { it.box.empty? }

      private def farthest_end = Circle.new(0.0).to(ways.flat_map(&:ends))

      private def ways = pairs.map { |now, before| now - before }

      private def pairs
        mark.curves.zip(was.curves) #: Array[[Curve, Curve]]
      end
    end
  end
end
