# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Bow
      def initialize(radius, steps)
        @radius = radius
        @steps = steps
      end

      def ways = (0..@steps).map { way(it.fdiv(@steps)) }

      private def way(share)
        angle = (share - 0.5) * Math::PI
        Way.new(Math.cos(angle), Math.sin(angle)) * @radius
      end
    end
    private_constant :Bow
  end
end
