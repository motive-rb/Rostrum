# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Print < Data.define(:path, :wave, :ffmpeg)
    BT709 = "scale=out_color_matrix=bt709:out_range=tv,setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709:range=tv"
    OPTIONS = ["-vf", BT709, "-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p", "-movflags", "+faststart"].freeze

    def initialize(path:, wave: path.sub(/(\.\w+)?\z/, ".wav"), ffmpeg: ["ffmpeg"]) = super

    def options = OPTIONS

    def make(film, camera)
      check_ffmpeg
      Recording.new(encoder(film)).record(film, camera)
    end

    def check_ffmpeg
      # With more than the command in the array, no shell reads it.
      Process.wait(spawn(*ffmpeg, "-version", in: File::NULL, out: File::NULL, err: File::NULL))
    rescue SystemCallError
      raise IOError, absence
    end

    private def encoder(film) = Encoder.new(output: self, fps: film.fps, sound: soundtrack(film.score))

    private def absence
      command = ffmpeg.first
      return "Writing a video takes ffmpeg, and there's no #{command} on the PATH. Install it from https://ffmpeg.org, or add its folder to the PATH." if File.basename(command) == command

      "Writing a video takes ffmpeg, and #{command} can't be run. Install ffmpeg from https://ffmpeg.org, or give the path of the one you have."
    end

    private def soundtrack(score) = score && wave.tap { File.binwrite(it, score.encoded) }
  end

  class Still < Data.define(:path, :ffmpeg)
    OPTIONS = %w[-frames:v 1 -update 1].freeze

    def initialize(path:, ffmpeg: ["ffmpeg"]) = super

    def options = OPTIONS

    def make(frame) = Recording.new(Encoder.new(output: self, fps: 1)).close_after(frame)
  end
end
