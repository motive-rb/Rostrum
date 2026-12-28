# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Reach
      attr_reader :box

      def initialize(box, around)
        @box = box
        @around = around
      end

      def fade(opacity) = opacity.positive? || @box = Box::NOWHERE

      def shadow(shadow)
        cast = @around.cast(shadow)
        @box |= @box + cast.box if cast.visible?
      end

      def clip(clip) = @box = Box.union(@around.windows(clip).map { @box & it }.reject(&:empty?))

      def blend(_mode) = nil
    end
  end
end
