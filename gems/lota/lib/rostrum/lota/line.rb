# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[cap bow].each { require_relative it }

module Rostrum
  module Lota
    class Line
      def initialize(outlines, width, fineness)
        @outlines = outlines
        radius = width / 2.0
        @ways = Bow.new(radius, fineness.half_turn(radius)).ways
      end

      def marks = { replace: @outlines.flat_map(&:sides).map { it.points(@ways) } }
    end
    private_constant :Line
  end
end
