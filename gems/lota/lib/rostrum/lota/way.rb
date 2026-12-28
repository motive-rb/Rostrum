# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Way < Data.define(:across, :down)
      def self.each_of(numbers)
        pairs = numbers.each_slice(2).to_a #: Array[[Float, Float]]
        pairs.map { |across, down| new(across, down) }
      end

      def *(other) = Way.new(across * other, down * other)

      def +(other) = Way.new(across + other.across, down + other.down)

      def -(other) = self + (other * -1.0)

      def cross(other) = (across * other.down) - (down * other.across)

      def length = Math.hypot(across, down)

      def unit = length.zero? ? RIGHT : self * (1.0 / length)

      def over(width, height) = [across / width, down / height]

      def to_a = [across, down]

      NOWHERE = new(0.0, 0.0)
      RIGHT = new(1.0, 0.0)
    end
    private_constant :Way
  end
end
