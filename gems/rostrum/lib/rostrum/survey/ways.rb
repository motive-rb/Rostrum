# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    module Ways
      SLIVER = 1e-9

      module_function def flat?(ways) = longest(ways).then { |longest| ways.all? { sliver?(longest, it) } }

      module_function def sliver?(longest, way) = area(longest, way).abs <= SLIVER * longest.abs2

      module_function def longest(ways) = ways.max_by(&:abs) || 0i

      module_function def area(one, other)
        (one.conj * other).imag #: Float
      end
    end
  end
end
