# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Cast < Data.define(:matrix)
      HALF_A_PIXEL = 0.5

      def moved(across, along)
        ((right * across) + (down * along)).rect #: [Float, Float]
      end

      def blurred(blur) = even?(blur) ? blur * matrix.stretch : raise(ArgumentError, "Core Graphics can't blur a shadow further one way than the other, as the matrix over this one does. Put the shadow around the Placed picture instead of inside it")

      private def even?(blur) = blur / 2.0 * lopsidedness <= HALF_A_PIXEL

      # Under a matrix that stretches alike both ways, down is right, turned a
      # quarter, or a quarter back when the matrix mirrors. How far down is from the
      # nearer of the two is how much further the matrix stretches one way than the
      # other.
      private def lopsidedness = [1i, -1i].map { gap(it) }.min

      private def gap(quarter)
        (down - (right * quarter)).abs #: Float
      end

      private def right = Complex(matrix.a, matrix.b)

      private def down = Complex(matrix.c, matrix.d)
    end
    private_constant :Cast
  end
end
