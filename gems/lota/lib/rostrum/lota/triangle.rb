# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Triangle < Data.define(:hub, :from, :to)
      TURNS = { 1 => :right, -1 => :left }.freeze #: Hash[Integer?, Rostrum::Lota::turn]

      def self.fan(outline)
        hub = outline.first #: Way
        sides = outline.each_cons(2).drop(1) #: Array[[Way, Way]]
        sides.map { |from, to| new(hub, from, to) }
      end

      def turn = TURNS[area <=> 0.0]

      private def area = reach(from).cross(reach(to))

      private def reach(corner) = corner - hub
    end
  end
end
