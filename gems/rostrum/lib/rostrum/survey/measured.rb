# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Measured < Data.define(:words, :width, :height)
      def self.by(ruler, words) = words.font.then { |font| new(words, ruler.width(words.text, font), tall(ruler.metrics(font))) }

      def self.tall(metrics) = metrics.ascent + metrics.descent

      def rect = Rect.new(left, top, width, height)

      private def left = words.x - (width / 2)

      private def top = words.y - (height / 2)
    end
  end
end
