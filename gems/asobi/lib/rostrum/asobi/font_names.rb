# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class FontNames < Data.define(:names)
      DEFAULTS = { weight: 400, spacing: 0.0 }.freeze

      def self.of(font) = new(TaggedWord::Options.new(options(font)).font.to_s)

      def self.options(font) = { font: font.family, weight: font.weight, spacing: font.spacing }.reject { |name, value| DEFAULTS[name] == value }

      def font(size) = Rostrum::Font.new(family:, size:, weight:, spacing:)

      def to_s = names

      def family = tagged.family

      def weight = Integer(tagged.written(:weight) || 400)

      def spacing = Float(tagged.written(:spacing) || 0.0)

      private def tagged = FontTags::Names.new(names)
    end
    private_constant :FontNames
  end
end
