# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Wearing
      attr_reader :look

      def initialize(look, matrix)
        @look = look
        @matrix = matrix
      end

      def fade(opacity) = wear(opacity: opacity * (@look.opacity || 1.0))

      def shadow(shadow) = add(Cast.new(shadow, Slant.of(@matrix)).placed(@matrix.stretch))

      def clip(clip) = add(clip.with(window: placed(clip.window)))

      def blend(mode) = wear(blend: mode)

      private def placed(window) = (@matrix == Setting::LEVEL) ? window : Placed.new(@matrix, window)

      private def add(effect) = wear(effects: [*@look.effects, effect])

      private def wear(**members) = @look = @look.with(**members)
    end
  end
end
