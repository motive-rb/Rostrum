# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

module Rostrum
  module Asobi
    # The player in asobi 0.5.3 adds up the slices of a kaleidoscope, and has no way to
    # say so of a look. CSS names the blend plus-lighter, as asobi's SVG does, and a
    # canvas names it lighter.
    Edits.add("check.js", { "B: word(/^(screen|" => "B: word(/^(plus-lighter|screen|" })
    Edits.add("paint.js", { "sheet: o.sheet, blend: o.blend," => "sheet: o.sheet, blend: o.blend === \"plus-lighter\" ? \"lighter\" : o.blend," })

    # asobi 0.5.3 cuts a look's layer to the look's region. For words, that has room for
    # letters as wide as the words' size, and 0.8 of it above and below their middle. A
    # spacing goes past the one, and a font with flourishes, such as Zapfino, past the
    # other.
    Edits.add("paint.js", {
      "room: o.region, // a look" => "region: o.region, // a look",
      "  else box = k === HOLE ? null : bounds(p, n.n);" => "  else box = k === HOLE ? null : n.region ? reach(p, n) : bounds(p, n.n);",
      "// Grows box by the corners of q under the matrix a ... f." => <<~JS.chomp,
        // How far look n draws: its region, and what is in it, whose words this file
        // guesses large, with how far each effect goes beyond that.
        function reach(p, n) {
          var q = bounds(p, n.n), [x, y, w, h] = n.region.map(num);
          return q && n.fx.reduce((box, x) => {
            var shadow = x[0] === "shadow", m = shadow ? 3 * num(x[3]) : x[0] === "glow" || x[0] === "blur" ? 3 * num(x[1]) : 0;
            return spread(box, [box[0] - m, box[1] - m, box[2] + m, box[3] + m], 1, 0, 0, 1, shadow ? num(x[1]) : 0, shadow ? num(x[2]) : 0);
          }, spread([x, y, x + w, y + h], q, 1, 0, 0, 1, 0, 0));
        }

        // Grows box by the corners of q under the matrix a ... f.
      JS
    })
  end
end
