# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Specimen < Data.define(:font, :text)
      include Saved

      SIDE = 100

      MEASURE = <<~JS
        (() => {
          const context = document.createElement("canvas").getContext("2d");
          const picture = AsobiPaint.prepare(AsobiCheck.reel(REEL));
          picture.draw(context, #{SIDE}, #{SIDE}, {});
          const [, , , font, width, ascent, descent] = picture.words.find(Boolean);
          context.font = font;
          return { width, ascent, descent, cap_height: context.measureText("H").actualBoundingBoxAscent };
        })()
      JS

      def html = "<!doctype html>\n<html><body>\n#{scripts}<script>window.measured = #{MEASURE.sub('REEL') { ::Asobi::Reel.script_json(reel) }}</script>\n</body></html>\n"

      def typeface = font.with(spacing: 0.0)

      def reel = ::Asobi::Reel.of(Writer.art(Rostrum::Words.new(text:, font:, x: 0.0, y: 0.0)), paper: [SIDE, SIDE])

      private def scripts = ::Asobi::Reel::PAINTER.map { "<script>#{::Asobi::Reel.inline_js(it)}</script>\n" }.join
    end
  end
end
