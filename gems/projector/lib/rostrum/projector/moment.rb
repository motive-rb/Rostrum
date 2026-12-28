# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Moment < Data.define(:film, :seconds)
      def self.read(film, typed) = Seconds.number?(typed) ? new(film, typed.to_f) : raise(Refusal, "#{typed.inspect} isn't a time in seconds, such as 7 or 7.25: #{Seconds.length(film)}")

      def shot = Shot.new(film, shown, to_s)

      def shown = frames.any_at?(seconds) ? frames.showing(seconds) : refuse

      def passed = frames.any_by?(seconds) ? frames.over(seconds) : refuse

      def before?(other) = seconds < other.seconds

      def to_s = Seconds.text(seconds)

      private def refuse = raise(Refusal, "There's no moment at #{self}: #{Seconds.length(film)}")

      private def frames = Frames.new(film)
    end
    private_constant :Moment
  end
end
