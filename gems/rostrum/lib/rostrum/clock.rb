# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Clock < Data.define(:fps)
    def time(frame) = frame.fdiv(fps).round(6) #: Float
  end
  private_constant :Clock
end
