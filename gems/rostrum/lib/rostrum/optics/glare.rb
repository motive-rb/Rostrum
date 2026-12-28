# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    class Glare < Data.define(:light)
      REACH = 7.0

      def shown = (light.peak > 1.0) ? eased.full : light

      private def eased = Fade.new(full, 1.0 - lack).light

      private def full = Seen.of(light.full)

      private def lack = cut.lack * share

      private def cut = Seen.of(Light.new(light.amounts.cut(1.0)))

      private def share = (REACH + 1.0) / (REACH + light.peak)
    end
  end
end
