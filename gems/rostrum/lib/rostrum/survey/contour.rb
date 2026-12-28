# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Contour < Data.define(:curves)
      def box = curves.reduce(ends) { |box, curve| curve.grow(box) }

      def flat? = Ways.flat?(points.map { it - points.first })

      private def ends = Box.around(curves.flat_map(&:ends))

      private def points = curves.flat_map(&:points)
    end
  end
end
