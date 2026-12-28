# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Shift < Data.define(:feature, :output, :camera, :tag)
      def photograph = keep(yield(feature.shot_by(camera)))

      private def keep(shot) = output.keep(shot.png(camera), shot.label, tag)
    end
  end
end
