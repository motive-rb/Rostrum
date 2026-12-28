# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Moments < Data.define(:film, :list)
      LONGEST = 80

      def self.read(film, typed) = new(film, times(typed).map { Moment.read(film, it) })

      def self.times(typed) = "#{typed} ".split(",", -1).map(&:strip)

      def shot = Shot.new(film.with(scene: Held.new(sheet)), 0.0, to_s)

      def to_s = (every.size > LONGEST) ? ends : every

      private def every = list.join("-")

      private def ends = "#{list.first}-#{list.last}-of-#{list.size}"

      private def sheet = film.sheet(*list.map(&:shown))
    end
    private_constant :Moments

    class Held < Data.define(:picture)
      def at(_time) = picture
    end
    private_constant :Held
  end
end
