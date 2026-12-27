# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  # What one member of a value takes, and the form it is kept in.
  class Slot < Data.define(:takes, :patterns, :form, :note)
    def self.one_of(takes, *patterns) = new(takes:, patterns:, form: Kept.method(:value), note: "")

    def self.number = one_of("a real number", Kept.method(:real?))

    def self.optional_number = one_of("a real number or nil", Kept.method(:real?), NilClass)

    def self.count = number.with(form: Kept.method(:count))

    def self.text = one_of("a String", String)

    def self.bytes = text.with(form: -> (value) { value.b.freeze })

    def self.picture = one_of("a picture", Drawable).with(note: "; Rostrum::Path.of makes one from anything with commands")

    def self.pictures = List.new("an Array of pictures", picture)

    def self.found(value) = case value
    when NilClass, TrueClass, FalseClass, Symbol then value.inspect
    else with_article(value.class.to_s)
    end

    def self.with_article(name) = "#{name.start_with?(/[AEIOU]/) ? 'an' : 'a'} #{name}"

    def keep(value) = fits?(value) ? form.call(value) : raise(ArgumentError, refusal(yield, value))

    private def fits?(value) = patterns.any? { it === value }

    private def refusal(place, value) = "#{place} takes #{takes}, not #{Slot.found(value)}#{note}"
  end
  private_constant :Slot
end
