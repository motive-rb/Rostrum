# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Easel
      STEP = 64

      attr_reader :pen, :margin

      def initialize(pen, stage)
        @pen = pen
        @margin = 0
        @shelf = Shelf.new { |margin| Cel.new(self, Sheet.canvas(pen.graphics, stage, margin), margin) }
      end

      def cel(drawing, reach = 0.0) = @shelf.lend(beyond(reach)) do |cel|
        paint(cel, &drawing)
        yield cel
      end

      private def beyond(reach) = @margin + ((reach / STEP).ceil * STEP)

      private def paint(cel, &) = on(cel.margin) { cel.paint(@pen.transforms.matrix, it, &) }

      private def on(margin)
        outer = @margin
        @margin = margin
        yield margin - outer
      ensure
        @margin = outer
      end
    end
  end
end
