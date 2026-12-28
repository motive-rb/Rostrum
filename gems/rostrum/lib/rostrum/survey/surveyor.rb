# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Surveyor < Data.define(:marks, :setting)
      def rect(rect) = mark(Rect, tracer.rect(rect))

      def path(path) = mark(Path, tracer.path(path))

      def words(words) = mark(words.text, tracer.words(words))

      def image(image) = mark(image.png, tracer.image(image), setting.bare)

      def placed(placed) = inside(setting.under(placed.matrix), [placed.picture])

      def styled(styled) = within(styled)

      def group(group) = within(group)

      def blended(arrangement) = within(arrangement)

      private def tracer = setting.tracer

      private def mark(thing, path, around = setting) = path && marks.push(Mark.new(thing, path, around))

      private def within(arrangement) = inside(setting.inside(arrangement.look), arrangement.pictures)

      private def inside(setting, pictures)
        inner = with(setting:)
        pictures.each { it.draw(inner) }
      end
    end
  end
end
