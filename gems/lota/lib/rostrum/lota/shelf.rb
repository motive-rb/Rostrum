# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Shelf
      def initialize(&making)
        @making = making
        @spare = Hash.new { |spare, margin| spare[margin] = [] }
      end

      def lend(margin)
        spare = @spare[margin]
        cel = spare.pop || @making.call(margin)
        yield cel
        spare << cel
      end
    end
    private_constant :Shelf
  end
end
