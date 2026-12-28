# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Outline < Data.define(:corners, :closed)
      def self.round(rect)
        left, top, width, height = rect.to_a
        right = left + width
        bottom = top + height
        new(Way.each_of([left, top, right, top, right, bottom, left, bottom]), true)
      end

      def self.from(start) = new([start], false)

      def start = corners.first #: Way

      def finish = corners.last #: Way

      def sides = Side.along(closed ? [*corners, start] : corners)
    end
    private_constant :Outline
  end
end
