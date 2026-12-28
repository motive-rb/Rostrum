# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Trio < Data.define(:first, :second, :third)
      def self.of(numbers)
        first, second, third = numbers #: [Float, Float, Float]
        new(first, second, third)
      end

      def self.all(number) = new(number, number, number)

      def map = Trio.new(yield(first), yield(second), yield(third))

      def cut(most) = map { [it, most].min }

      def sum(weights) = weights.call(first, second, third)

      def mix(other, amount)
        pairs = to_a.zip(other.to_a) #: Array[[Float, Float]]
        Trio.of(pairs.map { |from, to| Weights.part(from, to, amount) })
      end

      def max = [first, second, third].max

      def to_a = [first, second, third]
    end
  end
end
