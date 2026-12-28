# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[kinds slot slot/factories slot/list].each { require_relative it }

module Rostrum
  class Kept < Data
    def self.value(value) = value.is_a?(Numeric) ? Float(value) : unchanging(value)

    def self.unchanging(value) = value.is_a?(Array) ? value.map { Kept.value(it) }.freeze : copy(value)

    def self.copy(value) = (value.is_a?(String) && !value.frozen?) ? value.dup.freeze : value

    def self.real?(value) = value.is_a?(Numeric) && value.real?

    def self.count(value) = (value % 1).zero? ? value.to_i : value.to_f

    def self.shared(slots) = Ractor.make_shareable(slots)

    def initialize(**members) = super(**members.to_h { |name, value| [name, keep(name, value)] })

    def marshal_dump = to_h

    def marshal_load(members) = __send__(:initialize, **members)

    private def keep(name, value) = (slot = slots[name]) ? slot.keep(value) { place(name) } : value

    private def place(name) = "#{self.class.to_s.delete_prefix('Rostrum::')}'s #{name}"
  end
  private_constant :Kept
end
