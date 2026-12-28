# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Optics
    module Levels
      module_function def light(level) = LIGHT.fetch(level) { decoded(level.clamp(0, 255) / 255.0) }

      module_function def level(light) = EDGES.bsearch_index { light < it } || 255

      module_function def decoded(value) = (value <= 0.04045) ? value / 12.92 : raised((value + 0.055) / 1.055)

      module_function def raised(value) = (value * value).then { it * Root.of(it, 5) }

      LIGHT = (0..255).to_h { [it, decoded(it / 255.0)] }.freeze
      EDGES = (0...255).map { decoded((it + 0.5) / 255.0) }.freeze
    end
  end
end
