# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Frames < Data.define(:film)
      def any_at?(seconds) = any_by?(seconds) && seconds != film.seconds

      def any_by?(seconds) = seconds.between?(0, film.seconds)

      def showing(seconds) = [0.0, *film.times.take_while { it <= seconds }].max

      def over(seconds) = later(seconds) || film.seconds

      private def later(seconds) = film.times.find { it >= seconds }
    end
    private_constant :Frames
  end
end
