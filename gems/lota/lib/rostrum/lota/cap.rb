# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Cap < Data.define(:middle, :slant)
      def self.toward(middle, heading) = new(middle, Slant.heading(heading))

      def points(ways) = ways.flat_map { corner(it).to_a }

      private def corner(way) = middle + slant.toward(way.across, way.down)
    end
    private_constant :Cap
  end
end
