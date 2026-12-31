# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

# Gives asobi's text a spacing, in the picture's units, which goes after every letter:
#
#   text("ruby", spacing: 2)     2 more units
#   text("ruby", spacing: -0.5)  closer together
#
# The spacing goes through asobi as the name of a font, such as asobi-spacing-2, at the
# front of the text's font names. Chrome 159, Firefox 162, and WebKit 27.2 skip a
# name they can't find and use the next one.

require "asobi"
require "asobi/live"

module Asobi
  module TextSpacing
    def self.edits = {
      # Ruby would warn of a constant here at every save of a sketch, when asobi's live
      # view loads the files beside the sketch again.
      "p.parts = []; p.tables = [];" => <<~'JS'.chomp,
        p.parts = []; p.tables = [];
        p.spacings = reel.fonts.map((names) => +(/asobi-spacing-(-?[\d.]+)/.exec(names.join()) || [0, 0])[1]);
      JS
      "m = t.ctx.measureText(sh[1]);" => "t.ctx.letterSpacing = p.spacings[sh[3]] * k + \"px\"; m = t.ctx.measureText(sh[1]);",
      "if (!z) t.ctx.font = w[3], z" => "if (!z) t.ctx.letterSpacing = p.spacings[sh[3]] + \"px\", t.ctx.font = w[3], z",
      "  if (t.align !== w[2]) ctx.textAlign" => "  ctx.letterSpacing = p.spacings[sh[3]] + \"px\";\n  if (t.align !== w[2]) ctx.textAlign",
      "extent(p.shapes[n.s], p.looks[n.l]), n.a" => "extent(p.shapes[n.s], p.looks[n.l], p.spacings[p.shapes[n.s][3]]), n.a",
      "function extent(sh, look) {" => "function extent(sh, look, spacing) {",
      "i = r.length * sh[2] * 1.2;" => "i = r.length * (sh[2] * 1.2 + Math.max(spacing, 0));",
    }

    def self.tag(spacing)
      number = Check.number(spacing, word: :text, name: :spacing, example: "text(\"ruby\", spacing: 2)")
      "asobi-spacing-#{Asobi.fmt(number)}"
    end

    def self.edit(js)
      check(js)
      js.gsub(Regexp.union(edits.keys), edits)
    end

    def self.check(js) = edits.each_key { |passage| js.scan(passage).one? || refuse(passage) }

    def self.refuse(passage) = raise(KeyError.new("Asobi::TextSpacing edits the paint.js of asobi 0.5.3, and that of #{VERSION} differs at #{passage}", key: passage))

    def self.paint_js = Reel.inline_js(Live::WEB_FILES["/web/paint.js"].first)

    module Word
      def text(string = "asobi", spacing: nil, **options)
        font = options[:font]
        names = spacing&.then { |given| [TextSpacing.tag(given), font || Drawing::FONT].join(", ") }
        super(string, **options, font: names || font)
      end
    end

    module WriteSVG
      def text(*) = super.sub(/<text (.*?font-family="[^"]*?)asobi-spacing-(-?[\d.]+), /, '<text letter-spacing="\2" \1')
    end

    module Player
      def inline_js(path) = (File.basename(path) == "paint.js") ? TextSpacing.edit(super) : super
    end

    module Serve
      private def web_file(socket, address) = address.end_with?("/paint.js") ? respond(socket, "200 OK", "text/javascript; charset=utf-8", TextSpacing.paint_js) : super
    end
  end
  private_constant :TextSpacing

  Shapes.prepend(TextSpacing::Word)
  SVG::Writer.singleton_class.prepend(TextSpacing::WriteSVG)
  Reel.singleton_class.prepend(TextSpacing::Player)
  Live::Server.prepend(TextSpacing::Serve)
end
