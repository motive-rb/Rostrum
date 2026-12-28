# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Setting < Data.define(:matrix, :look, :around)
      LEVEL = Matrix.translation(0.0, 0.0)
      FRAME = new(matrix: LEVEL, look: Look::AROUND, around: [])

      def under(placing) = with(matrix: matrix * placing)

      def inside(inner) = with(look: painted(inner), around: [Around.new(inner, matrix), *around])

      def worn = around.reduce(look.with(stroke_width: line)) { |worn, enclosing| enclosing.put_on(worn) }

      private def painted(inner) = Look.new(**inner.inside(look).paints)

      private def line
        width = look.stroke_width #: Float
        width * matrix.stretch
      end
    end
  end
end
