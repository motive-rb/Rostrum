# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Measurer < Data.define(:ruler, :shapes)
      def initialize(ruler:, shapes: Tracer) = super

      def rect(rect) = shapes.rect(rect)

      def path(path) = shapes.path(path)

      def words(words) = words.text.match?(/[^[:space:]]/) ? rect(measured(words)) : nil

      def image(image) = rect(Tracer.box(image))

      private def measured(words) = ruler ? Measured.by(ruler, words).rect : refuse(words.text)

      private def refuse(text) = raise(ArgumentError, "Words can't say how far they reach, since the camera has the font: put a Rostrum::Path of the letters in place of the words #{text.inspect}, or give a ruler, such as the camera, as ruler:")
    end
  end
end
