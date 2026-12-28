# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "names"
require_relative "press"

module Rostrum
  class Projector
    class Output < Data.define(:names, :ffmpeg)
      def initialize(names:, ffmpeg: ["ffmpeg"]) = super

      def part(moments) = with(names: names.with(moments:))

      def wave = names.wave

      def check_ffmpeg = press.check(names.video(nil))

      def write_once(feature) = File.exist?(wave) || write(feature.wave)

      def write(score) = written(wave) { File.binwrite(it, score.encoded) }

      def record(film, camera, name)
        written(wave, names.video(name)) { press.shoot(film, camera, it) }
        film
      end

      def keep(bytes, camera) = written(names.picture(camera)) { File.binwrite(it, bytes) }

      def save(screening) = written(names.page) { screening.save(it) }

      private def press = Press.new(ffmpeg:, wave:)

      private def written(*paths)
        names.make_folder
        yield paths.last
        paths.each { puts it }
      end
    end
    private_constant :Output
  end
end
