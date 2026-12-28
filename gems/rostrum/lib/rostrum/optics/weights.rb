# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    module Weights
      module_function def of(row) = row.then { |first, second, third| sum(first, second, third) }

      module_function def sum(first, second, third) = -> (one, two, three) { (first * one) + (second * two) + (third * three) }

      module_function def part(from, to, amount) = (from * (1.0 - amount)) + (to * amount)
    end
  end
end
