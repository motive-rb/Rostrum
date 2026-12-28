# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Matrices
      module_function def read(affine) = Rostrum::Matrix.new(*affine.to_h.values.map(&:to_f))

      module_function def write(matrix) = ::Asobi::Affine.new(*matrix.deconstruct)

      module_function def placed(placed, writer) = ::Asobi::Transformed.new(writer.art(placed.picture), write(placed.matrix))

      module_function def moved(point, art)
        right, down = point
        (right.zero? && down.zero?) ? art : ::Asobi::Transformed.new(art, ::Asobi::Affine.translate(right, down))
      end
    end
  end
end
