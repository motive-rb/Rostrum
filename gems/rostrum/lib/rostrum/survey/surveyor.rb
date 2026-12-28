# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Surveyor < Data.define(:marks, :setting)
      def rect(rect) = mark(tracer.rect(rect))

      def path(path) = mark(tracer.path(path))

      def words(words) = mark(tracer.words(words))

      def image(image) = mark(tracer.image(image), setting.bare)

      def placed(placed) = inside(setting.under(placed.matrix), [placed.picture])

      def styled(styled) = within(styled)

      def group(group) = within(group)

      def blended(arrangement) = within(arrangement)

      private def tracer = setting.tracer

      private def mark(path, around = setting) = path && marks.push(Mark.new(path, around))

      private def within(arrangement) = inside(setting.inside(arrangement.look), arrangement.pictures)

      private def inside(setting, pictures) = with(setting:).then { |survey| pictures.each { it.draw(survey) } }
    end
  end
end
