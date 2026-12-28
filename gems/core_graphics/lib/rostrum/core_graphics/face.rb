# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Face < Data.define(:font, :metrics)
      def self.of(step, font) = new(font, Rostrum::Metrics.new(ascent: step.CTFontGetAscent(font), descent: step.CTFontGetDescent(font), cap_height: step.CTFontGetCapHeight(font)))

      def middle = -metrics.middle(0.0)
    end
    private_constant :Face
  end
end
