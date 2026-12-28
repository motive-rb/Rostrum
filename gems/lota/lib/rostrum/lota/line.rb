# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[cap bow fineness].each { require_relative it }

module Rostrum
  module Lota
    class Line
      def initialize(outlines, width, fineness)
        @outlines = outlines
        radius = width / 2.0
        @ways = Bow.new(radius, fineness.half_turn(radius)).ways
      end

      def marks = { replace: @outlines.flat_map { Side.along([*it, *it.first(1)]) }.map { it.points(@ways) } }
    end
  end
end
