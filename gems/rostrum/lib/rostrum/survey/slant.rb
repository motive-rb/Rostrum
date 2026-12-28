# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Slant < Data.define(:right, :down, :corner)
      def self.of(matrix) = matrix.to_a.then { |across_x, across_y, down_x, down_y, across, along| new(Complex(across_x, across_y), Complex(down_x, down_y), Complex(across, along)) }

      def self.alike(right, middle) = new(right, right * 1i, middle - (right * middle))

      def way(step) = (right * step.real) + (down * step.imag)

      def point(spot) = way(spot) + corner

      def *(other) = Slant.new(way(other.right), way(other.down), point(other.corner))

      def sides = [right, down]

      def flat? = Ways.flat?(sides)

      def inverse = Undoing.new(self).undone

      def matrix = Matrix.new(*to_h.values.flat_map(&:rect))
    end
  end
end
