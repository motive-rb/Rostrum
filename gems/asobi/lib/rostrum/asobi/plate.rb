# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require_relative "asobi_ext/edits"

module Rostrum
  module Asobi
    class Plate < ::Asobi::ImageFile
      OWN = { fill: ::Asobi::Style::OWN, stroke: "none" }.freeze

      def self.of(png)
        width, height = size(png)
        new(path: "image.png", id: id(png), kind: :png, width:, height:, turn: 1, data: png)
      end

      def self.inside(png) = of(png).then { it.with(src: it.data_uri) }

      def self.id(png) = Digest::SHA256.hexdigest(png)[0, 12].to_s

      def self.size(png) = png.byteslice(16, 8).to_s.unpack("NN") #: [Integer?, Integer?]

      def beside(page)
        path = File.join(page, name = "assets/#{id}.png")
        File.binwrite(path, data) unless File.exist?(path)
        with(src: name, data: "")
      end

      def art(width, height) = ::Asobi::Styled.new(art: ::Asobi::Image.new(self, width, height), style: OWN)

      module Exempt
        def check_together(files) = super(files.grep_v(Plate))
      end
      ::Asobi::ImageFile.singleton_class.prepend(Exempt)
    end
    private_constant :Plate

    Edits.add("check.js", {
      "list(v, 1, 16, \"images\")" => "list(v, 1, Infinity, \"images\")",
      "MAX_IMAGE: 14000000" => "MAX_IMAGE: 20000000",
    })
  end
end
