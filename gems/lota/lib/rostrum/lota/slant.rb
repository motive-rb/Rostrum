# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Slant < Data.define(:right, :down)
      def self.of(matrix) = matrix.to_a.then { |across_x, across_y, down_x, down_y| new(Way.new(across_x, across_y), Way.new(down_x, down_y)) }

      def self.heading(way) = new(way, Way.new(-way.down, way.across))

      def toward(across, along) = (right * across) + (down * along)

      def length = Math.hypot(right.length, down.length)
    end
    private_constant :Slant
  end
end
