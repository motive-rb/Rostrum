# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Step < Data.define(:name, :numbers)
    COUNTS = { move: 2, line: 2, cubic: 6, close: 0 }.freeze

    def self.of(command) = command.is_a?(Array) ? new(command.first, command.drop(1)) : new(nil, [])

    def known? = counted? && real?

    def under(slant) = [name, points.map { slant.point(it) }]

    private def points = numbers.each_slice(2).map { |across, along| Complex(across, along) }

    private def counted? = COUNTS[name] == numbers.size

    private def real? = numbers.all? { Kept.real?(it) }
  end
  private_constant :Step
end
