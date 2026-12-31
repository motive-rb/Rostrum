# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"
require_relative "tagged_word"
require_relative "tagged_svg"

module Rostrum
  module Asobi
    FontTags.add(option: :spacing, attribute: "letter-spacing") { ::Asobi.fmt(::Asobi::Check.number(it, word: :text, name: :spacing, example: "text(\"ruby\", spacing: 2)")) }

    Edits.add("paint.js", {
      "p.parts = []; p.tables = [];" => <<~'JS'.chomp,
        p.parts = []; p.tables = [];
        p.spacings = reel.fonts.map((names) => +(/asobi-spacing-(-?[\d.]+)/.exec(names.join()) || [0, 0])[1]);
      JS
      "m = t.ctx.measureText(sh[1]);" => "t.ctx.letterSpacing = p.spacings[sh[3]] * k + \"px\"; m = t.ctx.measureText(sh[1]);",
      "if (!z) t.ctx.font = w[3], z" => "if (!z) t.ctx.letterSpacing = p.spacings[sh[3]] + \"px\", t.ctx.font = w[3], z",
      "  if (t.align !== w[2]) ctx.textAlign" => "  ctx.letterSpacing = p.spacings[sh[3]] + \"px\";\n  if (t.align !== w[2]) ctx.textAlign",
    })
  end
end
