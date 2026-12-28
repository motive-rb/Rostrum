# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Tracking < Data.define(:lota, :spacing)
      def width(text) = advance(text) + (spacing * text.size)

      def letters(text, left) = spacing.zero? ? [[text, left]] : spaced(text.chars, left)

      private def spaced(letters, left)
        [*letters, ""].each_cons(2).map do |pair|
          placed = [pair.fetch(0), left] #: [String, Float]
          left += step(pair)
          placed
        end
      end

      private def step(pair) = kerned(pair) + spacing

      # From one letter's pen to the next one's, the pair's kerning included.
      # It comes from the width of the pair, so that a spaced line goes by the
      # same measure as #width.
      private def kerned(pair) = advance(pair.join) - advance(pair.fetch(1))

      private def advance(text) = lota.width(text)
    end
    private_constant :Tracking
  end
end
