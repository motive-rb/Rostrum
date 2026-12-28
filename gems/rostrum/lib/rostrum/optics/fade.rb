# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Fade < Data.define(:from, :goal)
      def light = settled(faded(1.0))

      private def settled(light)
        nearer = faded(light.peak)
        nearer.as_bright?(light) ? nearer : settled(nearer)
      end

      private def faded(peak) = from.whiter(share(dimmed(peak))).light

      private def dimmed(peak) = goal * Root.cube(peak)

      private def share(lightness) = (lightness - from.lightness) / from.lack
    end
  end
end
