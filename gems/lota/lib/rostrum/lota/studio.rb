# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Studio < Data.define(:easel, :typeface, :pictures, :blur)
      WHITE = Rostrum::Color.new(red: 255, green: 255, blue: 255)

      def self.of(lota, stage, typeface)
        pen = Pen.new(lota)
        new(Easel.new(pen, stage), typeface, Pictures.new(lota), Blur.new(pen.graphics))
      end

      def pen = easel.pen

      def show(image)
        pen.ink(WHITE)
        pictures.plate(image).draw(pen.graphics)
      end

      def words(words) = Words.new(easel, typeface.face(words.font), words)
    end
    private_constant :Studio
  end
end
