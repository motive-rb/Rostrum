# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Fan < Data.define(:turn, :triangles)
      def self.each_of(corners)
        # A triangle with no area has nil for its turn, and chunk leaves it out.
        runs = Triangle.fan(corners).chunk(&:turn).to_a #: Array[[turn, Array[Triangle]]]
        runs.map { |turn, triangles| new(turn, triangles) }
      end

      def points = [*start, *triangles.map(&:to)].flat_map(&:to_a)

      private def start = triangles.first.then { [it.hub, it.from] }
    end
    private_constant :Fan
  end
end
