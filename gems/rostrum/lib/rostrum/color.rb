# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Color < Kept.define(:red, :green, :blue, :alpha)
    SLOTS = { red: Slot.count, green: Slot.count, blue: Slot.count, alpha: Slot.number }.freeze
    private_constant :SLOTS

    def initialize(red:, green:, blue:, alpha: 1.0) = super

    def fractions = [red / 255.0, green / 255.0, blue / 255.0, alpha]

    def faded(opacity) = with(alpha: alpha * opacity)

    private def slots = SLOTS
  end

  Color::BLACK = Color.new(red: 0, green: 0, blue: 0)
end
