# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Triangle < Data.define(:hub, :from, :to)
      TURNS = { 1 => :right, -1 => :left }.freeze #: Hash[Integer?, Rostrum::Lota::turn]

      def self.fan(corners)
        hub = corners.first #: Way
        Side.along(corners).drop(1).map { new(hub, it.from, it.to) }
      end

      def turn = TURNS[area <=> 0.0]

      private def area = reach(from).cross(reach(to))

      private def reach(corner) = corner - hub
    end
    private_constant :Triangle
  end
end
