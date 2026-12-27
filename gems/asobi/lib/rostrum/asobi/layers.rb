# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Layers
      module_function def read(entries) = Effects.read(entries)

      module_function def write(effects) = of(effects).first

      module_function def over(effects) = of(effects).drop(1)

      module_function def of(effects) = effects.map { Effects.entry(it) }.each_with_object([]) { |(kind, effect), layers| with_room(layers, kind)[kind] = effect }

      module_function def with_room(layers, kind)
        last = layers.last
        (last && !last.key?(kind)) ? last : layers.push({}).last
      end
    end
  end
end
