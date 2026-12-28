# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Dressing
      module_function def around(look, art) = put(look) { dressed(it, art) }

      module_function def put(look)
        first, *others = Layers.of(look)
        others.reduce(yield({ **Looks.write(look), effects: first }.compact)) { |art, effects| worn({ effects: }, art) }
      end

      module_function def dressed(style, art) = (style.key?(:effects) || dressed?(art)) ? worn(style, art) : ::Asobi.restyle(art) { it.merge(style) }

      module_function def worn(style, art) = ::Asobi::Styled.new(art:, style:)

      module_function def dressed?(art) = case art
        when ::Asobi::Transformed then dressed?(art.art)
        when ::Asobi::Styled, ::Asobi::Many then art.style.any?
        else false
      end
    end
  end
end
