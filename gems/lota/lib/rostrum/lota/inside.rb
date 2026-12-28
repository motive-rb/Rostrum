# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Inside < Data.define(:outlines, :rule)
      COUNTS = Ractor.make_shareable({ nonzero: { right: :incrementwrap, left: :decrementwrap }, evenodd: { right: :invert, left: :invert } }) #: Hash[Symbol, Hash[Rostrum::Lota::turn, Symbol]]

      def marks = counted.transform_values { it.map(&:points) }

      private def counted = fans.group_by { count.fetch(it.turn) }

      private def fans = outlines.flat_map { Fan.each_of(it.corners) }

      private def count = COUNTS.fetch(rule)
    end
    private_constant :Inside
  end
end
