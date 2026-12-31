# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Texts
      class Painted < Data.define(:string, :size, :font, :origin, :x, :y)
        def centered? = origin == :center
      end

      module_function def read(words) = words.centered? ? centered(words) : raise(Unsupported, "words lined up by their #{words.origin}")

      module_function def centered(words) = Rostrum::Words.new(text: words.string, font: font(words), x: words.x, y: words.y)

      module_function def font(words) = FontNames.new(words.font).font(words.size)

      module_function def write(words) = Matrices.moved([words.x, words.y], letters(words.text, words.font))

      module_function def letters(text, font) = ::Asobi::Text.new(string: text, size: font.size, font: FontNames.of(font).to_s)
    end
    private_constant :Texts
  end
end
