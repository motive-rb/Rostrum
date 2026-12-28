# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Marks < Data.define(:each)
      def self.of(picture, tracer) = new(Surveyor.new([], Setting.new(tracer:)).tap { picture.draw(it) }.marks)

      def outlines = each.map(&:outline)

      def boxes = each.map(&:box).reject(&:empty?)

      def parts = each.map(&:part)

      def moved_since(earlier) = (parts == earlier.parts) ? distances(earlier).max || 0.0 : nil

      def bounds = Box.union(boxes).rect

      private def distances(earlier)
        pairs = each.zip(earlier.each) #: Array[[Mark, Mark]]
        pairs.map { |mark, was| Motion.new(mark, was).distance }
      end
    end
  end
end
