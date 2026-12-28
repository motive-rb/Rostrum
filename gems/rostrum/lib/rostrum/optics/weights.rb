# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    module Weights
      module_function def sum(weights, numbers)
        pairs = weights.zip(numbers) #: Array[[Float, Float]]
        pairs.sum { |weight, number| weight * number }
      end

      module_function def between(one, other, amount)
        pairs = one.zip(other) #: Array[[Float, Float]]
        pairs.map { |from, to| part(from, to, amount) }
      end

      module_function def part(from, to, amount) = (from * (1.0 - amount)) + (to * amount)
    end
  end
end
