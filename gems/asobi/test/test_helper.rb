# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

# Poka-Yoke Mutation loads this file before the tests, which don't load Minitest
# themselves: in the gate, tasks/run_tests.rb has loaded it.
require "minitest"
require "tmpdir"
require "zlib"
require "rostrum/asobi"

# PNG files of one color, in RGB.
module Dots
  def self.chunk(type, data) = [data.bytesize].pack("N") + type + data + [Zlib.crc32(type + data)].pack("N")

  def self.of(width, height, color) = "\x89PNG\r\n\x1A\n".b + chunk("IHDR", [width, height, 8, 2, 0, 0, 0].pack("NNC5")) +
    chunk("IDAT", Zlib.deflate(("\0".b + (color * width)) * height)) + chunk("IEND", "")

  # A pixel whose red is +red+.
  def self.png(red) = of(1, 1, [red, 0, 0].pack("C3"))
end

# A 4 by 2 PNG of red, in a folder of its own.
module Red
  PNG = Dots.of(4, 2, "\xFF\0\0".b)
  PATH = File.join(Dir.mktmpdir, "red.png").tap { File.binwrite(it, PNG) }
  Minitest.after_run { FileUtils.rm_rf(File.dirname(PATH)) }
end
