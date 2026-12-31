# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "asobi"

module Rostrum
  module Asobi
    module FontTags
      LIST = {}

      def self.add(option:, attribute:, &number) = LIST[option] = Tag.new(option:, attribute:, number:)

      def self.all = LIST.sort.map(&:last)

      class Tag < Data.define(:option, :attribute, :number)
        def name(value) = "asobi-#{option}-#{number.call(value)}"

        def name_from(options) = options[option]&.then { name(it) }

        def written_in(names) = names[pattern, 1]

        def svg_from(names) = written_in(names)&.then { %(#{attribute}="#{it}" ) }

        def off(names) = names.gsub(pattern, "")

        private def pattern = /asobi-#{option}-(-?[\d.]+), /
      end

      class Names < Data.define(:names)
        def family = FontTags.all.reduce(names) { |rest, tag| tag.off(rest) }

        def written(option) = LIST.fetch(option).written_in(names)

        def attributes = FontTags.all.reverse.filter_map { it.svg_from(names) }.join
      end
    end
    private_constant :FontTags
  end
end
