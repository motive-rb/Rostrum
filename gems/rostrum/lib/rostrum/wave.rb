# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[wave/chunk wave/format].each { require_relative it }

module Rostrum
  class Wave
    def self.read(file) = riff?(file) ? new(Chunk.all(file)) : raise(ArgumentError, "A score answers the bytes of a WAVE file as encoded, and this one doesn't")

    def self.riff?(file) = file.byteslice(0, Chunk::RIFF).to_s.b.match?(/\ARIFF.{4}WAVE\z/mn)

    def initialize(chunks) = @chunks = chunks

    def cut(from, to) = Chunk.file([format, chunk("data").part(layout.between(from, to))])

    private def layout = Format.of(format.data)

    private def format = chunk("fmt ")

    private def chunk(type) = @chunks.find { it.type == type } || raise(ArgumentError, "The score's WAVE file lacks its #{type.strip} chunk")
  end

  class Excerpt < Data.define(:score, :from, :to)
    def encoded = Wave.read(score.encoded).cut(from, to)
  end
  private_constant :Wave, :Excerpt
end
