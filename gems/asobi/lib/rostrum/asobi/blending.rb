# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Blending
      NAMES = { multiply: "multiply", add: "plus-lighter" }.freeze #: Hash[Rostrum::blend, String]

      module_function def read(name) = name ? { blend: NAMES.key(name) || raise(Unsupported, "a look's blend #{name}") } : {}

      module_function def entries(look) = look.to_h.slice(:blend).compact.map { |kind, blend| [kind, name(blend)] }

      module_function def name(blend) = NAMES.fetch(blend) { raise ArgumentError, "rostrum-asobi can't draw the blend #{blend.inspect}" }
    end
    private_constant :Blending
  end
end
