# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class HandedOver < Data.define(:object, :wanted)
    def member(name) = lookup(name).call

    def members(names) = names.map { member(it) }

    def numbers(names) = names.map { number(it) }

    def number(name) = real(name, member(name))

    private def real(name, value) = Kept.real?(value) ? value : refuse("its #{name} isn't a number")

    private def lookup(name)
      object.public_method(name)
    rescue NameError
      refuse("#{object.class} lacks #{name}")
    end

    private def refuse(found) = raise(ArgumentError, "#{wanted}, and #{found}")
  end
  private_constant :HandedOver
end
