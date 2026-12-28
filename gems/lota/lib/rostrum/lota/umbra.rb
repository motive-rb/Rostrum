# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Umbra
      def initialize(studio, shadow)
        @easel = studio.easel
        @blur = studio.blur
        @cast = Cast.under(@easel.pen.transforms.matrix, shadow)
      end

      def under(drawing) = cel(drawing) do |shape|
        cast(shape)
        shape.over
      end

      private def cast(shape) = cel(-> { @blur.smear(shape, @cast.across) }) { @blur.smear(it, @cast.along, @cast.placing) }

      private def cel(drawing, &) = @easel.cel(drawing, @cast.reach, &)
    end
    private_constant :Umbra
  end
end
