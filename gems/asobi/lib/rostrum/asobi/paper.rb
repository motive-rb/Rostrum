# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Paper < Data.define(:stage)
      def setting = { on: Paints.css(stage.background), paper: [stage.width, stage.height], controls: false }

      def centered(art)
        left, up = stage.whole.middle
        art.move(left:, up:)
      end

      def reel(art) = ::Asobi::Reel.of(centered(art), **setting)

      def frame(png) = Rostrum::Frame.new(stage.width, stage.height, :png, png)
    end
    private_constant :Paper
  end
end
