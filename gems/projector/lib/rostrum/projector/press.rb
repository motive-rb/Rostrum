# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Press < Data.define(:ffmpeg, :wave)
      def check(video) = film_print(video).check_ffmpeg

      def shoot(film, camera, video) = film_print(video).make(film, Meter.around(camera, film, video))

      private def film_print(video) = Rostrum::Print.new(path: video, wave:, ffmpeg:)
    end
    private_constant :Press
  end
end
