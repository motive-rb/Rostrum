# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

module Rostrum
  module Asobi
    # The player in asobi 0.5.3 rounds a font's ascent and descent to whole pixels
    # at the size that it measures the words at. Rostrum::Metrics#middle rounds them
    # at the font's size, and a matrix over the words stretches that rounding with
    # them.
    Edits.add("paint.js", {
      "up = Math.round(m.fontBoundingBoxAscent); down = Math.round(m.fontBoundingBoxDescent);" => <<~JS.chomp,
        t.ctx.font = p.weights[sh[3]] + sh[2] + "px " + p.families[sh[3]];
        var own = t.ctx.measureText(sh[1]);
        up = Math.round(own.fontBoundingBoxAscent) * k; down = Math.round(own.fontBoundingBoxDescent) * k;
      JS
    })

    # Chrome stands a level baseline on a whole pixel. The player in asobi 0.5.3 draws
    # words that move on a layer, and moves the layer the rest of the way. It takes the
    # words of a camera's picture for words at rest, and leans words by quarters of a
    # pixel once the picture before had more than eight that moved. A film's picture is
    # the same whichever was drawn before it, so here all words go on layers, but for
    # those whose baseline is on a whole pixel already. A layer is a pixel larger than
    # the canvas, so that one that moves up still covers the last row.
    Edits.add("paint.js", {
      "var FEW = 8;" => "var FEW = Infinity;",
      "function goes(p, n) { return p.go || n.m || T && T.H[n.s]; }" => "function goes() { return true; }",
      "  if (Math.min(Math.abs(a), Math.abs(b)) < 5e-4) {" => <<~JS.chomp,
        v = Math.abs(b) < 5e-4 ? b * sh[5] + d * y + f : a * sh[5] + c * y + e;
          if (Math.min(Math.abs(a), Math.abs(b)) < 5e-4 && Math.abs(v - Math.round(v)) > 1 / 256) {
      JS
      "v - g : v + g), 0, a, b, c, d, e, f);" => "v - g : v + g), 1, a, b, c, d, e, f);",
    })
  end
end
