# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Type
      attr_reader :step

      def initialize(step)
        @step = step
        @fonts = Fonts.new(step)
      end

      def line(words) = @step.CTLineCreateWithAttributedString(attributed(words))

      private def attributed(words) = @step.const_get(:NSAttributedString).alloc.init_with_string(words.text, attributes: attributes(words.font))

      def width(line) = @step.CTLineGetTypographicBounds(line, nil, nil, nil)

      def advance(text, font) = width(line(Rostrum::Words.new(text:, font:, x: 0.0, y: 0.0)))

      def metrics(font) = @fonts.metrics(font)

      def middle(font, scale) = @fonts.middle(font, scale)

      private def attributes(font) = { @step.const_get(:KCTFontAttributeName) => @fonts[font], @step.const_get(:KCTForegroundColorFromContextAttributeName) => true }.merge(spaced(font.spacing))

      # Core Text kerns a line only while it has no kern attribute: one of 0
      # turns the font's kerning off, and any other is added to it.
      private def spaced(spacing) = spacing.zero? ? {} : { @step.const_get(:KCTKernAttributeName) => spacing }
    end
  end
end
