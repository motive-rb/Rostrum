# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "asobi_ext/edits"
require_relative "asobi_ext/text_weight"

module Rostrum
  module Asobi
    # The player in asobi 0.5.1 rounds a font's ascent and descent to whole pixels
    # at the size the words are drawn at, so they move against the shapes beside
    # them as a picture zooms. Rostrum::Metrics#middle rounds them at the font's
    # size, and a matrix over the words stretches that rounding with them.
    Edits.add("paint.js", {
      "up = Math.round(m.fontBoundingBoxAscent); down = Math.round(m.fontBoundingBoxDescent);" => <<~JS.chomp,
        t.ctx.font = p.weights[sh[3]] + sh[2] + "px " + p.families[sh[3]];
        var own = t.ctx.measureText(sh[1]);
        up = Math.round(own.fontBoundingBoxAscent) * k; down = Math.round(own.fontBoundingBoxDescent) * k;
      JS
    })

    # Chrome moves each letter's baseline to a whole pixel, so words would jump while
    # the shapes beside them slide. Its geometricPrecision moves letters across more
    # smoothly, but not up or down, and draws them thinner than words at rest. Leaning
    # the words a little moves them by quarters of a pixel, and tilts a long line.
    Edits.add("paint.js", {
      "function words(p, s, t, k, F, S, lw) {" => <<~JS.chomp,
        // Draws words s on target t, whose matrix is m. Chrome stands a baseline that runs
        // straight across or along the canvas on a whole pixel. So one that belongs between
        // two is drawn on a layer, on the nearest, and the layer goes the rest of the way.
        function stand(p, s, t, m, F, S, lw) {
          var sh = p.shapes[s], k = size(m), w = metrics(p, s, k, t), ink = w[7], x = sh[5], y = sh[6] + w[1], g = S === null ? 0 : lw / 2;
          var right = rest(m[0] * x + m[2] * y + m[4], m[0]), down = rest(m[1] * x + m[3] * y + m[5], m[1]), q, X, Y, W, H, L;
          if (!right && !down) return words(p, s, t, k, F, S, lw);
          q = spread(nowhere(), [x - ink.actualBoundingBoxLeft / k - g, y - ink.actualBoundingBoxAscent / k - g,
            x + ink.actualBoundingBoxRight / k + g, y + ink.actualBoundingBoxDescent / k + g], ...m);
          X = Math.max(Math.floor(q[0]), 0) - 2; W = Math.min(Math.ceil(q[2]), t.w || p.W) + 2 - X;
          Y = Math.max(Math.floor(q[1]), 0) - 2; H = Math.min(Math.ceil(q[3]), t.h || p.H) + 2 - Y;
          if (!(W > 4 && H > 4)) return; // off the canvas
          if (!(L = acquire(p, X, Y, W, H))) return words(p, s, t, k, F, S, lw);
          L.ctx.setTransform(m[0], m[1], m[2], m[3], m[4] - X - right, m[5] - Y - down);
          L.flat = false;
          words(p, s, L, k, F, S, lw);
          home(t);
          t.ctx.drawImage(L.canvas, 0, 0, W, H, X + right, Y + down, W, H);
          release(p, L);
        }

        // How far v, where a baseline is, lies from the pixel Chrome stands it on; 0 when
        // Chrome leaves it there, since the baseline leans by more than 1 in 2048.
        function rest(v, lean) {
          var r = v - Math.round(v);
          return Math.abs(lean) < 1 / 2048 && Math.abs(r) > 1 / 256 ? r : 0;
        }

        function words(p, s, t, k, F, S, lw) {
      JS
      "return words(p, n.s, t, size(M), F, S, look.w);" => "return stand(p, n.s, t, M, F, S, look.w);",
      "words(p, n.s, L, k, v.F, null);" => "stand(p, n.s, L, [m[0], m[1], m[2], m[3], m[4] - X + o.x, m[5] - Y + o.y], v.F, null);",
    })
  end
end
