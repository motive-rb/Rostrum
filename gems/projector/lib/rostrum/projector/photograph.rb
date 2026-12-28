# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Photograph < Data.define(:reader, :typed)
      def carry_out(booth, camera) = booth.shift(camera).photograph { reader.read(it, typed).shot }
    end
    private_constant :Photograph

    class Shot < Data.define(:film, :time, :label)
      def png(camera) = Shot.file(film.still(camera, time))

      def self.file(frame) = (frame.format == :png) ? frame.bytes : Rostrum::Image.of(frame, x: 0.0, y: 0.0).png
    end
    private_constant :Shot
  end
end
