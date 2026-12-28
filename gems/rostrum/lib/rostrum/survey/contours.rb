# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Contours
      def self.of(trace) = new.tap { |contours| trace.steps.each { |name, points| contours.public_send(name, *points) } }

      def initialize
        @contours = [] #: Array[Array[Curve]]
        @start = @at = nil
      end

      def move(start)
        contour = [] #: Array[Curve]
        @contours << contour
        @start = @at = start
      end

      def line(*points)
        move(points.first) unless @at
        @contours.last << Curve.new([@at, *points])
        @at = points.last
      end

      def cubic(*points) = line(*points)

      def close
        return unless @start

        line(@start)
        move(@start)
      end

      def curves = @contours.flatten(1)

      def box = Box.union(to_a.map(&:box))

      def inside = Box.union(to_a.reject(&:flat?).map(&:box))

      private def to_a = @contours.reject(&:empty?).map { Contour.new(it) }
    end
  end
end
