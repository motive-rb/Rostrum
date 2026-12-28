# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Layers
      module_function def of(look) = entries(look).each_with_object([]) { |(kind, effect), layers| with_room(layers, kind)[kind] = effect }

      module_function def entries(look) = [*look.effects.map { Effects.entry(it) }, *Blending.entries(look)]

      module_function def with_room(layers, kind)
        last = layers.last
        (last && !last.key?(kind)) ? last : layers.push({}).last
      end
    end
  end
end
