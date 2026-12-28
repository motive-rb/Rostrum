# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Ffmpeg < Data.define(:command)
    def check
      # With more than the command in the array, no shell reads it.
      running { Process.wait(spawn(*command, "-version", in: File::NULL, out: File::NULL, err: File::NULL)) }
    end

    def pipe(arguments) = running { IO.popen([*command, *arguments], "wb") }

    private def running
      yield
    rescue SystemCallError
      raise IOError, absence
    end

    private def absence
      name = command.first
      return "Writing a video takes ffmpeg, and there's no #{name} on the PATH. Install it from https://ffmpeg.org, or add its folder to the PATH." if File.basename(name) == name

      "Writing a video takes ffmpeg, and #{name} can't be run. Install ffmpeg from https://ffmpeg.org, or give the path of the one you have."
    end
  end
  private_constant :Ffmpeg
end
