# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Reader < Data.define(:rects, :paths, :texts, :photos)
      def self.picture(art) = new.picture(art)

      def initialize(rects: Rects, paths: Paths, texts: Texts, photos: Photos.new) = super

      def picture(art) = ::Asobi::Drawing.draw(art, self)

      def rect(*box) = rects.read(*box)

      def path(commands, fill_rule) = paths.read(commands, fill_rule)

      def text(*painted) = texts.read(::Asobi::FontTags::Words.new(*painted))

      def image(...) = photos.read(...)

      def nothing = together([])

      def transformed(affine, part) = Rostrum::Placed.new(Matrices.read(affine), picture(part))

      def styled(style, part) = Looks.around(Looks.read(style), inside(style).picture(part))

      def group(style, parts) = inside(style).together(parts, look: Looks.read(style))

      def together(parts, **look) = Rostrum::Group.new(pictures: parts.map { picture(it) }, **look)

      def circle(*) = raise(Unsupported, "a circle")

      def ellipse(*) = raise(Unsupported, "an ellipse")

      def reacting(*) = raise(Unsupported, "a part that reacts")

      private def inside(style) = with(photos: photos.inside(style))
    end

    class Unsupported < ArgumentError
      def initialize(what) = super("Rostrum's pictures can't hold #{what}, which asobi drew")
    end
  end
end
