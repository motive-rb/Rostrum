# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "zlib"

module Rostrum
  class Png < Data.define(:pixels)
    SIGNATURE = [137, 80, 78, 71, 13, 10, 26, 10].pack("C*").freeze
    UNFILTERED = [0].pack("C").freeze

    def self.chunk(type, data) = [data.bytesize, type, data, Zlib.crc32(data, Zlib.crc32(type))].pack("Na4a*N")

    def file = SIGNATURE + chunks.map { |type, data| Png.chunk(type, data) }.join

    private def chunks = { "IHDR" => header, "sRGB" => "\0", "IDAT" => compressed, "IEND" => "" }

    private def header = [pixels.width, pixels.height, 8, 6, 0, 0, 0].pack("NNC5")

    private def compressed = Zlib::Deflate.deflate(filtered, Zlib::BEST_SPEED)

    private def filtered = ["", *pixels.rows].join(UNFILTERED)
  end
  private_constant :Png
end
