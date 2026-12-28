# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Fineness
      OFF = 0.1
      MOST = 1024
      CUBIC = 0.75
      HALF_TURN = Math::PI * Math::PI / 8.0

      def self.steps(square)
        count = Math.sqrt(square)
        (count < MOST) ? [count.ceil, 1].max : MOST
      end

      def initialize(transforms) = @transforms = transforms

      def half_turn(radius) = Fineness.steps(HALF_TURN * parts(radius))

      def cubic(bend) = Fineness.steps(CUBIC * parts(bend))

      private def parts(length) = length.abs * scale / OFF

      private def scale = @scale ||= Slant.of(@transforms.matrix).length
    end
    private_constant :Fineness
  end
end
