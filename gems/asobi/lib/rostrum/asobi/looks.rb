# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Looks
      FIELDS = { fill: Paints, stroke: Paints, stroke_width: Numbers, opacity: Numbers }.freeze
      PLAIN = Rostrum::Look.new
      private_constant :FIELDS, :PLAIN

      module_function def read(style)
        known!(unknown(style))
        Rostrum::Look.new(**translated(:read) { style[it] }, **layered(style))
      end

      module_function def around(look, picture) = idle?(look, picture) ? picture : Rostrum::Styled.new(look, picture)

      module_function def idle?(look, picture) = look == PLAIN || (picture.is_a?(Rostrum::Image) && !look.layer?)

      module_function def layered(style) = { effects: Effects.read(style[:effects]), **Blending.read(style[:blend]) }

      module_function def known!(keys) = keys.empty? || raise(Unsupported, "a look's #{keys.join(' and ')}")

      module_function def unknown(style) = style.keys - [*FIELDS.keys, :effects, :blend]

      module_function def write(look) = translated(:write) { look.public_send(it) }.compact

      module_function def translated(way) = FIELDS.to_h { |name, kind| [name, kind.public_send(way, yield(name))] }
    end
  end
end
