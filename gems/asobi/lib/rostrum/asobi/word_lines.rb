# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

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
end
