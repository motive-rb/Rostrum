# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    module Amounts
      SLOT = Ractor.make_shareable(Slot.finite)

      module_function def light(red, green, blue) = Light.new(Trio.new(kept("red", red), kept("green", green), kept("blue", blue)))

      module_function def kept(name, given) = SLOT.keep(given) { "Color.of_light's #{name}" }.clamp(0.0..)
    end
  end
end
