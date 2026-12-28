# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Clock < Data.define(:fps)
    NEAR = 2e-6

    def time(frame) = frame.fdiv(fps).round(6) #: Float

    def shown(time)
      frame = nearest(time)
      ((frame - time).abs < NEAR) ? frame : time
    end

    private def nearest(time) = time((time * fps).round)
  end
  private_constant :Clock
end
