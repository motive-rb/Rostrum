# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Undoing < Data.define(:slant)
      def undone = Slant.new(*steps.map { Complex(across(it), along(it)) })

      private def steps = [1 + 0i, 1i, -slant.corner]

      private def across(way) = Ways.area(way, slant.down) / area

      private def along(way) = Ways.area(slant.right, way) / area

      private def area = Ways.area(slant.right, slant.down)
    end
  end
end
