# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Studio < Data.define(:easel, :typeface, :pictures, :blur)
      def self.of(lota, stage, typeface)
        pen = Pen.new(lota)
        new(Easel.new(pen, stage), typeface, Pictures.new(lota), Blur.new(pen.graphics))
      end

      def pen = easel.pen

      def words(words) = Words.new(pen, typeface.face(words.font), words)
    end
  end
end
