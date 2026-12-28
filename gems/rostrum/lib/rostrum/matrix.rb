# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Matrix < Kept.define(:a, :b, :c, :d, :e, :f)
    SLOTS = members.to_h { [it, Slot.number] }.freeze
    SLOT = Slot.one_of("a Rostrum::Matrix", self).with(note: "; Rostrum::Matrix.of makes one from anything with a to f")
    private_constant :SLOTS

    def *(other) = (Survey::Slant.of(self) * Survey::Slant.of(SLOT.keep(other) { "Matrix's *" })).matrix

    def inverse
      slant = Survey::Slant.of(self)
      slant.flat? ? raise(ArgumentError, "This matrix can't be inverted, since it flattens everything onto a line or a point: #{to_a}") : slant.inverse.matrix
    end

    def to_a = [a, b, c, d, e, f]

    def determinant = (a * d) - (b * c)

    def stretch = Math.sqrt(determinant.abs)

    private def slots = SLOTS
  end
end
