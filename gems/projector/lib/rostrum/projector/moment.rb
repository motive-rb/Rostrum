# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Moment < Data.define(:film, :seconds)
      NUMBER = /\A-?(\d+\.?\d*|\.\d+)\z/

      def self.read(film, typed) = typed.match?(NUMBER) ? new(film, typed.to_f) : raise(Refusal, "#{typed.inspect} isn't a time in seconds, such as 7 or 7.25: #{length(film)}")

      def self.length(film) = "the film is #{text(film.seconds)} seconds long."

      def self.text(seconds) = format("%.6f", seconds).sub(/\.?0+\z/, "")

      def shot = Shot.new(film, shown, to_s)

      def shown = there? ? frame : raise(Refusal, "There's no moment at #{self}: #{Moment.length(film)}")

      def to_s = Moment.text(seconds)

      private def there? = seconds >= 0 && seconds < film.seconds

      private def frame = [0.0, *before].max

      private def before = film.times.take_while { it <= seconds }
    end
  end
end
