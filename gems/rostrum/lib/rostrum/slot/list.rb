# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Slot
    # An Array, each of whose items fits one slot.
    class List < Data.define(:takes, :item)
      def keep(value, &place) = value.is_a?(Array) ? items(value, place) : raise(ArgumentError, "#{place.call} takes #{takes}, not #{Slot.found(value)}")

      private def items(values, place) = values.each_with_index.map { |value, index| item_at(index, value, place) }.freeze

      private def item_at(index, value, place) = item.keep(value) { "#{place.call}[#{index}]" }
    end
  end
end
