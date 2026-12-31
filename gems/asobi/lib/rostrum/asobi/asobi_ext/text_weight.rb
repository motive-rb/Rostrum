# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

# Gives asobi's text a weight, which is :normal, :bold, or a CSS font weight from
# 1 to 1000:
#
#   text("ruby", weight: :bold)
#   text("ruby", font: "system-ui", weight: 300)
#
# The weight goes through asobi as the name of a font, such as asobi-weight-700, at the
# front of the text's font names. Chrome 159, Firefox 162, and WebKit 27.2 skip a
# name they can't find and use the next one.

require "asobi"
require "asobi/live"

module Asobi
  module TextWeight
    def self.edits = {
      # Ruby would warn of a constant here at every save of a sketch, when asobi's live
      # view loads the files beside the sketch again.
      "  p.families = reel.fonts.map((names) => names.map(" => <<~'JS'.chomp,
        var WEIGHT = /^asobi-weight-(\d+)$/;
        p.weights = reel.fonts.map((names) => names.filter((n) => WEIGHT.test(n)).map((n) => WEIGHT.exec(n)[1] + " ").join(""));
        p.families = reel.fonts.map((names) => names.filter((n) => !WEIGHT.test(n)).map(
      JS
      "t.ctx.font = sh[2] * k + \"px \"" => "t.ctx.font = p.weights[sh[3]] + sh[2] * k + \"px \"",
      "t.align, sh[2] + \"px \"" => "t.align, p.weights[sh[3]] + sh[2] + \"px \"",
    }

    def self.number(weight)
      number = { normal: 400, bold: 700 }.fetch(weight, weight)
      return number if Integer === number && number.between?(1, 1000)

      raise Messages.error(ArgumentError, :bad_weight, got: weight.inspect)
    end

    def self.edit(js)
      check(js)
      js.gsub(Regexp.union(edits.keys), edits)
    end

    def self.check(js) = edits.each_key { |passage| js.scan(passage).one? || refuse(passage) }

    def self.refuse(passage) = raise(KeyError.new("Asobi::TextWeight edits the paint.js of asobi 0.5.3, and that of #{VERSION} differs at #{passage}", key: passage))

    def self.paint_js = Reel.inline_js(Live::WEB_FILES["/web/paint.js"].first)

    module Word
      def text(string = "asobi", weight: nil, **options)
        font = options[:font]
        names = weight&.then { |given| ["asobi-weight-#{TextWeight.number(given)}", font || Drawing::FONT].join(", ") }
        super(string, **options, font: names || font)
      end
    end

    module WriteSVG
      def text(*) = super.sub(/<text (.*?font-family="[^"]*?)asobi-weight-(\d+), /, '<text font-weight="\2" \1')
    end

    module Player
      def inline_js(path) = (File.basename(path) == "paint.js") ? TextWeight.edit(super) : super
    end

    module Serve
      private def web_file(socket, address) = address.end_with?("/paint.js") ? respond(socket, "200 OK", "text/javascript; charset=utf-8", TextWeight.paint_js) : super
    end
  end
  private_constant :TextWeight

  Messages.add(:bad_weight,
    en: "weight: is :normal, :bold or a whole number from 1 to 1000, like text(\"hi\", weight: :bold). You gave %{got}.",
    ja: "weight: には :normal、:bold、または 1〜1000 の整数を渡してください（いまは %{got}）。例：text(\"hi\", weight: :bold)")

  Shapes.prepend(TextWeight::Word)
  SVG::Writer.singleton_class.prepend(TextWeight::WriteSVG)
  Reel.singleton_class.prepend(TextWeight::Player)
  Live::Server.prepend(TextWeight::Serve)
end
