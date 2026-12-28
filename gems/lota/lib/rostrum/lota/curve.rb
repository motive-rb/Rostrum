# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Curve
      BINOMIAL = [1, 3, 3, 1].freeze

      def self.weights(time) = BINOMIAL.each_with_index.map { |count, index| Curve.term(count, index, time) }

      def self.term(count, index, time) = count * ((1 - time) ** (3 - index)) * (time ** index)

      def initialize(start, controls) = @corners = [start, *controls]

      def points = (1..Outlines::STEPS).map { point(Curve.weights(it.fdiv(Outlines::STEPS))) }

      private def point(weights) = weights.each_with_index.sum(Way::NOWHERE) { |weight, corner| @corners.fetch(corner) * weight }
    end
  end
end
