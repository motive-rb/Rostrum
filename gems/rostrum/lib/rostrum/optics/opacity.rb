# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Opacity < Data.define(:one, :other, :amount)
      def mixed = Weights.part(one, other, amount)

      def share = mixed.zero? ? amount : added / mixed

      private def added = amount * other
    end
  end
end
