# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Wave
    class Format < Data.define(:channels, :rate, :step, :bits)
      def self.of(bytes) = new(*bytes.unpack("x2vVx4vv"))

      def between(from, to) = plain? ? (place(from)...place(to)) : raise(ArgumentError, "The score's WAVE file is compressed, so it can't be cut")

      private def plain? = step == channels * whole_bytes

      private def whole_bytes = bits.ceildiv(8)

      private def place(time) = (time * rate).round * step
    end
  end
end
