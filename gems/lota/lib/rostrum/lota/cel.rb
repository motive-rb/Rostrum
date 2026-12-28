# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Cel
      OVER = %i[alpha premultiplied].freeze
      WINDOW = %i[add add zero zero srcalpha srcalpha].freeze
      BLENDS = Ractor.make_shareable({ multiply: [%i[add add dstcolor zero oneminussrcalpha one], %i[add add oneminusdstalpha oneminusdstalpha one one]], add: [%i[add add one one one one]] }) #: Hash[Rostrum::blend, Array[Array[Symbol]]]

      attr_reader :margin

      def initialize(easel, canvas, margin)
        @easel = easel
        @pen = easel.pen
        @canvas = canvas
        @margin = margin
      end

      def paint(matrix, further, &) = @pen.on(@canvas) do |graphics|
        graphics.translate(further, further)
        @pen.transforms.under(matrix, &)
      end

      def over(opacity = 1.0) = lay(Placing.faded(opacity)) { nil }

      def window = mix(WINDOW)

      def blend(mode) = BLENDS.fetch(mode).each { mix(it) }

      def lay(placing) = @pen.afresh do |graphics|
        graphics.blend_mode = OVER
        yield graphics, @canvas
        stamp(graphics, placing)
      end

      private def mix(state) = lay(Placing::WHOLE) { |graphics, _| graphics.blend_state = state }

      private def stamp(graphics, placing)
        graphics.color = placing.color
        graphics.draw(@canvas, *placing.from(@easel.margin - @margin))
      end
    end
    private_constant :Cel
  end
end
