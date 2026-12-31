# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "font_tags"

module Rostrum
  module Asobi
    module TaggedSVG
      class Words < Data.define(:string, :size, :font, :origin, :x, :y)
        def svg = yield(untagged).sub("<text ", "<text #{names.attributes}")

        def untagged = with(font: names.family)

        def names = FontTags::Names.new(font)
      end

      def text(*painted) = Words.new(*painted).svg { super(*it.deconstruct) }

      ::Asobi::SVG::Writer.singleton_class.prepend(self)
    end
    private_constant :TaggedSVG
  end
end
