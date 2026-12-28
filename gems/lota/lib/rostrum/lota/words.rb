# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "ring"

module Rostrum
  module Lota
    class Words
      def initialize(easel, face, words)
        @easel = easel
        @face = face
        @words = words
      end

      def write(look)
        outline(look) if look.strokes?
        fill(look) if look.fills?
      end

      private def outline(look)
        color = look.stroke #: Rostrum::Color
        @easel.fade(color) { |opaque| letters(opaque, Ring.of(look).ways) }
      end

      private def fill(look)
        color = look.fill #: Rostrum::Color
        letters(color, [Way::NOWHERE])
      end

      private def letters(color, ways)
        pen.ink(color)
        ways.each { print(corner + it) }
      end

      private def print(place) = @face.write(pen.graphics, text, place)

      private def pen = @easel.pen

      private def text = @words.text

      private def corner = @corner ||= @face.corner(text, Way.new(@words.x, @words.y))
    end
    private_constant :Words
  end
end
