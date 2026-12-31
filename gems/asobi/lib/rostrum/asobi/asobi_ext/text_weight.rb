# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"
require_relative "tagged_word"
require_relative "tagged_svg"

module Rostrum
  module Asobi
    module TextWeight
      NAMED = { normal: 400, bold: 700 }.freeze

      def self.number(weight)
        number = NAMED.fetch(weight, weight)
        return number if Integer === number && number.between?(1, 1000)

        raise ::Asobi::Messages.error(ArgumentError, :bad_weight, got: weight.inspect)
      end
    end
    private_constant :TextWeight

    FontTags.add(option: :weight, attribute: "font-weight") { TextWeight.number(it) }

    ::Asobi::Messages.add(:bad_weight,
      en: "weight: is :normal, :bold or a whole number from 1 to 1000, like text(\"hi\", weight: :bold). You gave %{got}.",
      ja: "weight: には :normal、:bold、または 1〜1000 の整数を渡してください（いまは %{got}）。例：text(\"hi\", weight: :bold)")

    Edits.add("paint.js", {
      "  p.families = reel.fonts.map((names) => names.map(" => <<~'JS'.chomp,
        var WEIGHT = /^asobi-weight-(\d+)$/;
        p.weights = reel.fonts.map((names) => names.filter((n) => WEIGHT.test(n)).map((n) => WEIGHT.exec(n)[1] + " ").join(""));
        p.families = reel.fonts.map((names) => names.filter((n) => !WEIGHT.test(n)).map(
      JS
      "t.ctx.font = sh[2] * k + \"px \"" => "t.ctx.font = p.weights[sh[3]] + sh[2] * k + \"px \"",
      "t.align, sh[2] + \"px \"" => "t.align, p.weights[sh[3]] + sh[2] + \"px \"",
    })
  end
end
