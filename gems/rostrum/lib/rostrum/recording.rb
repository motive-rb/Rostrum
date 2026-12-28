# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Recording
    def initialize(encoder)
      @encoder = encoder
      @pipe = nil
    end

    def record(film, camera)
      film.shoot(camera) { self << it }
      close
    end

    def close_after(frame)
      self << frame
      close
    end

    def <<(frame)
      (@pipe ||= @encoder.open(frame)).write(frame.bytes)
    rescue Errno::EPIPE
      close
      raise IOError, "ffmpeg stopped before it had every frame"
    end

    def close = @encoder.close(@pipe || raise(ArgumentError, "no frame came for ffmpeg to write"))
  end
end
