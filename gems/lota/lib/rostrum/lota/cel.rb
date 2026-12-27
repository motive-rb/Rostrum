# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Cel
      OVER = %i[alpha premultiplied].freeze
      WINDOW = %i[add add zero zero srcalpha srcalpha].freeze

      attr_reader :margin

      def initialize(easel, canvas, margin)
        @easel = easel
        @pen = easel.pen
        @canvas = canvas
        @margin = margin
      end

      def paint(matrix, further, &) = @pen.on(@canvas) do |graphics|
        graphics.clear
        graphics.translate(further, further)
        @pen.transforms.under(matrix, &)
      end

      def over(opacity = 1.0) = lay(Placing.faded(opacity)) { nil }

      def window = lay(Placing::WHOLE) { |graphics, _| graphics.blend_state = WINDOW }

      def lay(placing) = @pen.afresh do |graphics|
        graphics.blend_mode = OVER
        yield graphics, @canvas
        stamp(graphics, placing)
      end

      private def stamp(graphics, placing)
        graphics.color = placing.color
        graphics.draw(@canvas, *placing.from(@easel.margin - @margin))
      end
    end
  end
end
