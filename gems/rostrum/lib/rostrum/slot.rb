# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  # What one member of a value takes, and the form it is kept in.
  class Slot < Data.define(:takes, :patterns, :form, :note)
    def self.found(value) = case value
    when NilClass, TrueClass, FalseClass, Symbol, Numeric then value.inspect
    else with_article(value.class.to_s)
    end

    def self.with_article(name) = "#{name.start_with?(/[AEIOU]/) ? 'an' : 'a'} #{name}"

    def keep(value) = fits?(value) ? form.call(value) : raise(ArgumentError, refusal(yield, value))

    private def fits?(value) = patterns.any? { it === value }

    private def refusal(place, value) = "#{place} takes #{takes}, not #{Slot.found(value)}#{note}"
  end
  private_constant :Slot
end
