# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

module Rostrum
  module Asobi
    module FontTags
      WEIGHTS = { normal: 400, bold: 700 }.freeze
      TAG = /asobi-(weight|spacing)-(-?[\d.]+), /
      SPACED = "text(\"ruby\", spacing: 2)"
      ATTRIBUTES = { "weight" => "font-weight", "spacing" => "letter-spacing" }.freeze

      def self.weight(weight)
        number = WEIGHTS.fetch(weight, weight)
        return number if Integer === number && number.between?(1, 1000)

        raise ::Asobi::Messages.error(ArgumentError, :bad_weight, got: weight.inspect)
      end

      def self.attribute(tag, value) = %(#{ATTRIBUTES.fetch(tag)}="#{value}" )

      module Word
        def text(string = "asobi", **options) = super(string, **Tags.new(options).put)
      end

      module WriteSVG
        def text(*painted) = Words.new(*painted).svg { super(*it.deconstruct) }
      end
    end

    ::Asobi::Edits.add("paint.js", {
      "  p.families = reel.fonts.map((names) => names.map(" => <<~'JS'.chomp,
        var WEIGHT = /^asobi-weight-(\d+)$/;
        p.weights = reel.fonts.map((names) => names.filter((n) => WEIGHT.test(n)).map((n) => WEIGHT.exec(n)[1] + " ").join(""));
        p.families = reel.fonts.map((names) => names.filter((n) => !WEIGHT.test(n)).map(
      JS
      "t.ctx.font = sh[2] * k + \"px \"" => "t.ctx.font = p.weights[sh[3]] + sh[2] * k + \"px \"",
      "t.align, sh[2] + \"px \"" => "t.align, p.weights[sh[3]] + sh[2] + \"px \"",
    })

    ::Asobi::Edits.add("paint.js", {
      "p.parts = []; p.tables = [];" => <<~'JS'.chomp,
        p.parts = []; p.tables = [];
        p.spacings = reel.fonts.map((names) => +(/asobi-spacing-(-?[\d.]+)/.exec(names.join()) || [0, 0])[1]);
      JS
      "m = t.ctx.measureText(sh[1]);" => "t.ctx.letterSpacing = p.spacings[sh[3]] * k + \"px\"; m = t.ctx.measureText(sh[1]);",
      "  if (t.align !== w[2]) ctx.textAlign" => "  ctx.letterSpacing = p.spacings[sh[3]] + \"px\";\n  if (t.align !== w[2]) ctx.textAlign",
    })

    ::Asobi::Messages.add(:bad_weight,
      en: "weight: is :normal, :bold or a whole number from 1 to 1000, like text(\"hi\", weight: :bold). You gave %{got}.",
      ja: "weight: には :normal、:bold、または 1〜1000 の整数を渡してください（いまは %{got}）。例：text(\"hi\", weight: :bold)")

    ::Asobi::Shapes.prepend(FontTags::Word)
    ::Asobi::SVG::Writer.singleton_class.prepend(FontTags::WriteSVG)
  end
end

require_relative "font_tag_options"
require_relative "font_tag_words"
