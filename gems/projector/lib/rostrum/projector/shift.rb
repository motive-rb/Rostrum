# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Shift < Data.define(:feature, :output, :camera, :tag)
      def photograph = keep(yield(feature.shot_by(camera)))

      def record = shoot(yield(feature.shot_by(camera)))

      private def keep(shot) = files(shot).keep(shot.png(camera), tag)

      private def shoot(stretch) = files(stretch).record(scored(stretch), camera, tag)

      private def scored(stretch) = stretch.scored(feature.wave)

      private def files(made) = output.part(made.label)
    end
    private_constant :Shift
  end
end
