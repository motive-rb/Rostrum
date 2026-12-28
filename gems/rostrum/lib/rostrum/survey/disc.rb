# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Disc < Data.define(:radius, :slant)
      def box = Box.new(sides.transpose.map { Ways.span(it) } * 2)

      private def sides = slant.sides.map { (it * radius).rect }
    end
  end
end
