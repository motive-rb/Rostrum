# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Sheet < Data.define(:paper, :tab)
      def self.on(chrome, stage) = new(Paper.new(stage), chrome.tab(stage.width, stage.height))

      def shoot(pictures) = pictures.each_with_index { |picture, number| yield shot(picture, number) }

      private def shot(picture, number) = Undrawable.in_frame(number) { taken(reel(picture)) }

      private def reel(picture) = paper.reel(Writer.art(picture))

      private def taken(reel)
        tab.draw(reel)
        paper.frame(tab.screenshot)
      end
    end

    class Undrawable < ArgumentError
      def self.in_frame(number)
        yield
      rescue ArgumentError => error
        raise new(number, error)
      end

      def initialize(number, error) = super("Frame #{number}, counting from 0, can't be drawn: #{error.message}")
    end
  end
end
