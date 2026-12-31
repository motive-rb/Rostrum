# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Page
      FPS = ::Asobi::Canvas::FPS
      MINUTE = ::Asobi::Canvas::MAX_FRAMES

      SCRIPT = <<~JS
        // On the GPU, Chrome draws a few pixels a shade lighter or darker from one time
        // to the next, and once a canvas there is drawn on another, that one goes there
        // too. So every canvas is one that Chrome keeps off it.
        const { getContext } = HTMLCanvasElement.prototype;
        HTMLCanvasElement.prototype.getContext = function (kind) { return getContext.call(this, kind, { willReadFrequently: true }); };

        const canvas = document.querySelector("canvas");
        Object.assign(canvas, { width: innerWidth, height: innerHeight });
        const context = canvas.getContext("2d");
        const prepared = (reel) => AsobiPaint.prepare(AsobiCheck.reel(reel));

        // Whether Chrome can read a photo, once it has tried.
        const read = (photo) => new Promise((tell) => {
          if (photo.c.length) return tell(true);
          photo.addEventListener("load", () => tell(true));
          photo.addEventListener("error", () => tell(false));
        });

        // asobi's painter draws copies of a photo, 2048 pixels long at most, the largest
        // first. A longer photo goes before them, for where it is drawn at its size.
        function keepWhole(photo) {
          const [largest] = photo.c;
          if (largest && (largest.width < photo.width || largest.height < photo.height)) photo.c.unshift(photo);
        }

        async function draw(reel) {
          const picture = prepared(reel), readable = await Promise.all(picture.photos.map(read));
          picture.photos.forEach(keepWhole);
          picture.draw(context, canvas.width, canvas.height);
          return (reel.images || []).filter((_, i) => !readable[i]).map((image) => image.src);
        }

        function measure(reel) {
          const picture = prepared(reel);
          picture.draw(context, canvas.width, canvas.height);
          const [, , , font, , ascent, descent, , , width] = picture.words.find(Boolean);
          context.font = font;
          return { width, ascent, descent, cap_height: context.measureText("H").actualBoundingBoxAscent };
        }
      JS

      def self.html = "<!doctype html>\n<html><body style=\"margin: 0\"><canvas style=\"display: block\"></canvas>\n#{scripts.map { "<script>#{it}</script>\n" }.join}</body></html>\n"

      def self.scripts = [*::Asobi::Reel::PAINTER.map { ::Asobi::Reel.inline_js(it) }, SCRIPT]

      def self.kept_in(folder) = File.join(folder, "page.html").tap { File.write(it, html) }
    end
    private_constant :Page
  end
end
