# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Page
      FPS = ::Asobi::Canvas::FPS
      MINUTE = ::Asobi::Canvas::MAX_FRAMES

      SCRIPT = <<~JS
        const canvas = document.querySelector("canvas");
        Object.assign(canvas, { width: innerWidth, height: innerHeight });
        // Chrome keeps such a canvas off the GPU, on which a few pixels come out a
        // shade lighter or darker from one time to the next.
        const context = canvas.getContext("2d", { willReadFrequently: true });
        const prepared = (reel) => AsobiPaint.prepare(AsobiCheck.reel(reel));

        async function draw(reel) {
          const picture = prepared(reel);
          await Promise.all(picture.images.filter(Boolean).map((image) => image.decode()));
          picture.draw(context, canvas.width, canvas.height);
        }

        function measure(reel) {
          const picture = prepared(reel);
          picture.draw(context, canvas.width, canvas.height);
          const [, , , font, width, ascent, descent] = picture.words.find(Boolean);
          context.font = font;
          return { width, ascent, descent, cap_height: context.measureText("H").actualBoundingBoxAscent };
        }
      JS

      def self.html = "<!doctype html>\n<html><body style=\"margin: 0\"><canvas style=\"display: block\"></canvas>\n#{scripts.map { "<script>#{it}</script>\n" }.join}</body></html>\n"

      def self.scripts = [*::Asobi::Reel::PAINTER.map { ::Asobi::Reel.inline_js(it) }, SCRIPT]

      def self.kept_in(folder) = File.join(folder, "page.html").tap { File.write(it, html) }
    end
  end
end
