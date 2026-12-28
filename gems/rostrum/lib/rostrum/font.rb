# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Font < Kept.define(:family, :size, :weight, :spacing)
    SLOTS = Kept.shared({ family: Slot.text, size: Slot.number, weight: Slot.count, spacing: Slot.number })
    private_constant :SLOTS

    def initialize(family:, size:, weight: 400, spacing: 0.0) = super

    private def slots = SLOTS
  end
end
