# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Sheet
    class Grid < Data.define(:frame, :count)
      GAP = 1 / 24.0

      def initialize(frame:, count:)
        count.positive? || raise(ArgumentError, "A sheet takes one moment at least")
        super
      end

      def layout = Layout.new(across, down)

      private def across = span(frame.width, columns)

      private def down = span(frame.height, rows)

      private def columns = Integer.sqrt(count - 1) + 1

      private def rows = count.ceildiv(columns)

      private def span(length, parts) = Span.new(length, parts, shorter * GAP)

      private def shorter = [frame.width, frame.height].min
    end
  end
end
