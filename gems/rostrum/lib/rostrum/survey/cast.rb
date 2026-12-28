# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Cast < Data.define(:shadow, :matrix)
      def placed = way.rect.then { |right, down| shadow.with(right:, down:, blur:) }

      def way = Slant.of(matrix).way(step)

      private def step = Complex(shadow.right, shadow.down)

      private def blur = shadow.blur * matrix.stretch
    end
  end
end
