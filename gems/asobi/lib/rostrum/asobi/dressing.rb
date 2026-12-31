# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Dressing
      module_function def around(look, writer, art) = put(look, writer) { Coat.new(it, art).on }

      module_function def put(look, writer)
        first, *others = Layers.of(look, writer)
        others.reduce(yield({ **Looks.write(look), effects: first }.compact)) { |art, effects| Coat.cast(effects, art) }
      end
    end
    private_constant :Dressing

    class Coat < Data.define(:style, :art)
      def self.cast(effects, art) = new({ effects: }, art).worn

      def self.dressed?(art) = case art
        when ::Asobi::Transformed then dressed?(art.art)
        when ::Asobi::Styled, ::Asobi::Many then art.style.any?
        else false
      end

      def on = outside? ? around : ::Asobi.restyle(art) { it.merge(style) }

      def around
        # asobi's player fades a picture before the shadow and the blend that it has,
        # and a group once it is finished.
        fades? ? ::Asobi::Many.new(items: [art], style:) : worn
      end

      def worn = ::Asobi::Styled.new(art:, style:)

      private def outside? = effects? || Coat.dressed?(art)

      private def fades? = style.key?(:opacity) && !effects?

      private def effects? = style.key?(:effects)
    end
    private_constant :Coat
  end
end
