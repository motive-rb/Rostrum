# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Stretch < Data.define(:film, :from, :to)
    def initialize(film:, from:, to:)
      super
      inside? || raise(ArgumentError, "A film of #{film.seconds} seconds has no stretch from #{from} to #{to}")
    end

    def cut = film.with(seconds: (to - from).round(6), scene: self, score:)

    def at(time) = film.scene.at(whole(time))

    private def whole(time) = Clock.new(film.fps).shown(from + time)

    private def score = (whole = film.score) && Excerpt.new(whole, from, to)

    # A range covers neither an empty range nor one that runs backward.
    private def inside? = (0..(film.seconds)).cover?(from...to)
  end
  private_constant :Stretch
end
