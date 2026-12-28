# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Slot
    def self.one_of(takes, *patterns) = new(takes:, patterns:, form: Kept.method(:value), note: "")

    def self.number = one_of("a real number", Kept.method(:real?))

    def self.finite = one_of("a finite number", method(:finite?))

    def self.finite?(value) = Kept.real?(value) && Float(value).finite?

    def self.optional_number = one_of("a real number or nil", Kept.method(:real?), NilClass)

    def self.count = number.with(form: Kept.method(:count))

    def self.side = one_of("a whole number above 0", method(:side?)).with(form: :to_i.to_proc)

    def self.side?(value) = Kept.real?(value) && value.positive? && (value % 1).zero?

    def self.text = one_of("a String", String)

    def self.bytes = text.with(form: -> (value) { value.b.freeze })

    def self.picture = one_of("a picture", Drawable).with(note: "; Rostrum::Path.of makes one from anything with commands, and Rostrum::Image.of from pixels")

    def self.look = one_of("a Rostrum::Look", Look)

    def self.matrix = one_of("a Rostrum::Matrix", Matrix).with(note: "; Rostrum::Matrix.of makes one from anything with a to f")

    def self.pictures = List.new("an Array of pictures", picture)
  end
end
