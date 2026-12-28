# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"

module Rostrum
  class Wave
    class Chunk < Data.define(:type, :data)
      RIFF = 12
      HEAD = 8

      def self.all(file)
        bytes = StringIO.new(file.byteslice(RIFF..).to_s)
        chunks = [] #: Array[Chunk]
        chunks << read(bytes) until bytes.eof?
        chunks
      end

      def self.read(bytes)
        type, size = head(bytes)
        new(type, bytes.read(size).to_s).pass(bytes)
      end

      def self.head(bytes) = bytes.read(HEAD).to_s.unpack("a4V") #: [String, Integer?]

      def self.file(chunks) = new("RIFF", "WAVE#{chunks.map(&:bytes).join}").bytes

      def bytes = [type, size, data].pack("a4Va*x#{padding}")

      def part(range) = with(data: data.byteslice(range).to_s)

      def pass(bytes) = tap { bytes.read(padding) }

      private def padding = size % 2

      private def size = data.bytesize
    end
  end
end
