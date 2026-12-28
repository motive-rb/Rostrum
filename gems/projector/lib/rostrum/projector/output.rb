# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "names"

module Rostrum
  class Projector
    class Output < Data.define(:names, :ffmpeg)
      def initialize(names:, ffmpeg: ["ffmpeg"]) = super

      def part(moments) = with(names: names.with(moments:))

      def wave = names.wave

      def write_once(feature) = File.exist?(wave) || write(feature.wave)

      def write(score) = written(wave) { File.binwrite(it, score.encoded) }

      def record(film, camera, name) = film.tap { written(wave, names.video(name)) { shoot(film, camera, it) } }

      def keep(bytes, camera) = written(names.picture(camera)) { File.binwrite(it, bytes) }

      def save(screening) = written(names.page) { screening.save(it) }

      private def shoot(film, camera, video) = film_print(video).make(film, Meter.around(camera, film, video))

      private def film_print(video) = Rostrum::Print.new(path: video, wave:, ffmpeg:)

      private def written(*paths)
        names.make_folder
        yield paths.last
        paths.each { puts it }
      end
    end
  end
end
