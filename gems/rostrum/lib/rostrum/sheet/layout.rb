# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Sheet
    class Layout < Data.define(:across, :down)
      def shrunk(frames) = Placed.new(shrinking, Group.new(pictures: laid_out(frames)))

      private def laid_out(frames) = rows(frames).with_index.flat_map { |row, index| in_row(row, down.start(index)) }

      private def rows(frames) = frames.each_slice(across.parts)

      private def in_row(frames, top) = frames.each_with_index.map { |frame, index| Placed.new(Matrix.translation(across.start(index), top), frame) }

      private def shrinking = Matrix.scale(scale, about: [across.middle, down.middle])

      private def scale = [across, down].map(&:shrinking).min
    end
  end
end
