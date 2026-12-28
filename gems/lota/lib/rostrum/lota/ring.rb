# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Ring < Data.define(:width)
      WAYS = (0...16).map { Way.new(Math.cos(it * Math::PI / 8), Math.sin(it * Math::PI / 8)) }.freeze #: Array[Rostrum::Lota::Way]

      def self.of(look)
        width = look.stroke_width #: Float
        new(width)
      end

      def ways = WAYS.map { it * (width / 2.0) }
    end
    private_constant :Ring
  end
end
