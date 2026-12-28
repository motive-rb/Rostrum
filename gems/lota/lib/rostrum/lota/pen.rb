# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Pen
      attr_reader :graphics, :transforms

      def initialize(lota)
        @graphics = lota.const_get(:Graphics)
        @math = lota.const_get(:Math)
        @transforms = Transforms.new(lota)
      end

      def ink(color) = @graphics.color = color.fractions

      def fill(corners) = @math.triangulate(corners.flat_map(&:to_a)).each { @graphics.polygon(:fill, it) }

      def outline(corners, width)
        @graphics.line_width = width
        @graphics.polygon(:line, corners.flat_map(&:to_a))
      end

      def afresh
        @graphics.push(:all)
        @graphics.origin
        yield @graphics
      ensure
        @graphics.pop
      end

      def on(canvas) = afresh do |graphics|
        graphics.canvas = canvas
        yield graphics
      end
    end
  end
end
