# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Root < Data.define(:number, :degree)
      def self.of(number, degree) = number.zero? ? 0.0 : new(number, degree).below([1.0, number].max)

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
