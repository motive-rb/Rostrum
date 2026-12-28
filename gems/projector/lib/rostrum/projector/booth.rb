# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Booth < Data.define(:feature, :output, :lineup)
      def show
        player = player_of(preview)
        output.write_once(feature)
        player.show
      end

      def shoot(name)
        require_ffmpeg
        (name == "asobi") ? print_with_page : take(lineup.camera(name), name)
      end

      def require_ffmpeg
        output.check_ffmpeg
      rescue IOError => error
        raise Refusal, error.message
      end

      def shift(name) = Shift.new(feature:, output:, camera: lineup.camera(name), tag: (name unless name == "asobi"))

      def render(camera, as:)
        output.check_ffmpeg
        take(camera, as)
      end

      def print_with_page = output.save(player_of(take(asobi)))

      def player_of(film) = Player.of(film, output.wave)

      private def take(camera, name = nil) = output.record(feature.scored(camera), camera, name)

      private def preview = feature.shot_by(asobi)

      private def asobi = lineup.camera("asobi")
    end
    private_constant :Booth
  end
end
