# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Writer < Data.define(:rects, :paths, :texts, :images)
      def self.art(picture) = new.art(picture)

      def initialize(rects: Rects, paths: Paths, texts: Texts, images: Images) = super

      def art(picture) = picture.draw(self)

      def arts(pictures) = pictures.map { art(it) }

      def rect(rect) = rects.write(rect)

      def path(path) = paths.write(path)

      def words(words) = texts.write(words)

      def image(image) = images.write(image)

      def placed(placed) = Matrices.placed(placed, self)

      def styled(styled) = Dressing.around(styled.look, self, art(styled.picture))

      def group(group) = Dressing.put(group.look, self) { |style| ::Asobi::Many.new(items: arts(group.pictures), style:) }

      def blended(arrangement) = arrangement.is_a?(Rostrum::Group) ? group(arrangement) : styled(arrangement)
    end
  end
end
