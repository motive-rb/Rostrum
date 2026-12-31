# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class FontNames < Data.define(:names)
      DEFAULTS = { weight: 400, spacing: 0.0 }.freeze
      TAG = /asobi-(weight|spacing)-(-?[\d.]+), /

      def self.of(font) = new(::Asobi.text(**options(font)).font.to_s)

      def self.options(font) = { font: font.family, weight: font.weight, spacing: font.spacing }.reject { |name, value| DEFAULTS[name] == value }

      def font(size) = Rostrum::Font.new(family:, size:, weight:, spacing:)

      def to_s = names

      def family = names.gsub(TAG, "")

      def weight = Integer(tags.fetch("weight", 400))

      def spacing = Float(tags.fetch("spacing", 0.0))

      private def tags = names.scan(TAG).to_h
    end
    private_constant :FontNames
  end
end
