# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Cut < Data.define(:from, :to)
      def carry_out(booth, camera)
        booth.require_ffmpeg
        booth.shift(camera).record { Stretch.read(it, Moment.read(it, from), ending(it)) }
      end

      private def ending(film) = to ? Moment.read(film, to) : Moment.new(film, film.seconds)
    end
    private_constant :Cut

    class Stretch < Data.define(:film, :from, :to, :label)
      def self.read(film, first, last)
        stretch = new(film, first.shown, last.passed, "#{first}-#{last}")
        first.before?(last) ? stretch : raise(Refusal, "There's nothing from #{first} to #{last}: --from has to be before --to, and #{Seconds.length(film)}")
      end

      def scored(score) = film.with(score:).stretch(from, to)
    end
    private_constant :Stretch
  end
end
