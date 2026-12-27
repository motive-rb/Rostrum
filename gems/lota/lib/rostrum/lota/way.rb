# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Way < Data.define(:across, :down)
      def *(other) = Way.new(across * other, down * other)

      def +(other) = Way.new(across + other.across, down + other.down)

      def -(other) = self + (other * -1.0)

      def length = Math.hypot(across, down)

      def unit = length.zero? ? self : self * (1.0 / length)

      def over(width, height) = [across / width, down / height]

      def to_a = [across, down]
    end
  end
end
