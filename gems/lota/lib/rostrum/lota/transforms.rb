# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Transforms
      DEPTH = [0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0].freeze
      FAR = 1024.0

      def self.rows(matrix)
        across_x, across_y, down_x, down_y, right, down = matrix.to_a
        [across_x, down_x, 0.0, right, across_y, down_y, 0.0, down, *DEPTH]
      end

      def initialize(lota)
        @graphics = lota.const_get(:Graphics)
        @math = lota.const_get(:Math)
      end

      def under(matrix)
        @graphics.push
        @graphics.apply_transform(transform(matrix))
        yield
      ensure
        @graphics.pop
      end

      def matrix = Rostrum::Matrix.new(*pixel(FAR, 0.0), *pixel(0.0, FAR), *corner.to_a)

      private def pixel(right, down) = (goes(right, down) - corner).over(FAR, FAR)

      private def corner = goes(0.0, 0.0)

      private def goes(right, down)
        across, along = @graphics.transform_point(right, down)
        Way.new(across, along)
      end

      private def transform(matrix)
        transform = @math.const_get(:Transform).new
        transform.matrix = Transforms.rows(matrix)
        transform
      end
    end
    private_constant :Transforms
  end
end
