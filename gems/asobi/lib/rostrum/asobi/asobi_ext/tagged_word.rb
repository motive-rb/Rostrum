# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "font_tags"

module Rostrum
  module Asobi
    module TaggedWord
      class Options < Data.define(:options)
        def put = options.except(*FontTags::LIST.keys).merge(font:)

        def font = tags.empty? ? family : [*tags, family || ::Asobi::Drawing::FONT].join(", ")

        def family = options[:font]

        def tags = FontTags.all.filter_map { it.name_from(options) }
      end

      def text(string = "asobi", **options) = super(string, **Options.new(options).put)

      ::Asobi::Shapes.prepend(self)
    end
    private_constant :TaggedWord
  end
end
