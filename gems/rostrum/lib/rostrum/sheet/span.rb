# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Sheet
    class Span < Data.define(:length, :parts, :gap)
      def start(part) = first + (part * pitch)

      def shrinking = length / whole

      def middle = length / 2

      private def first = middle - (whole / 2)

      private def whole = (parts * pitch) - gap

      private def pitch = length + gap
    end
  end
end
