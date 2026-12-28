# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Box
      NOWHERE = Ractor.make_shareable(new([-Float::INFINITY] * 4))

      def self.at(point)
        across, along = point.rect #: [Float, Float]
        new([-across, -along, across, along])
      end

      def self.around(points) = union(points.map { at(it) })

      def self.union(boxes) = new([NOWHERE, *boxes].map(&:sides).transpose.map(&:max))
    end
  end
end
