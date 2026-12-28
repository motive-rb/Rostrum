# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Specimen < Data.define(:font, :text)
      SIDE = 100

      def typeface = font.with(spacing: 0.0)

      def reel = ::Asobi::Reel.of(Writer.art(Rostrum::Words.new(text:, font:, x: 0.0, y: 0.0)), paper: [SIDE, SIDE])
    end
    private_constant :Specimen
  end
end
