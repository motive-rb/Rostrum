# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Root < Data.define(:number, :degree)
      def self.of(number, degree) = new(number, degree).below([1.0, number].max)

      def self.cube(number) = (number < Float::MIN) ? 0.0 : largest(number, Math.cbrt(number))

      def self.largest(number, root) = lowered(number, raised(number, root))

      def self.raised(number, root) = over?(number, root) ? root : raised(number, root.next_float)

      def self.lowered(number, root) = over?(number, root) ? lowered(number, root.prev_float) : root

      def self.over?(number, root) = root * root * root > number

      def below(guess)
        nearer = step(guess)
        (nearer < guess) ? below(nearer) : guess
      end

      private def step(guess) = ((guess * others) + rest(guess)) / degree

      private def rest(guess) = number / power(guess)

      private def power(guess) = ([guess] * others).reduce(:*)

      private def others = degree - 1
    end
  end
end
