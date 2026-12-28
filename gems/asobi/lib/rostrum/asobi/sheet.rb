# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Sheet < Data.define(:paper, :tab, :album)
      def self.on(chrome, stage) = new(Paper.new(stage), chrome.tab(stage.width, stage.height), Album.new(chrome.profile))

      def shoot(pictures) = pictures.each_with_index { |picture, number| yield shot(picture, number) }

      private def shot(picture, number)
        Undrawable.in_frame(number) { draw(picture) }
        paper.frame(tab.screenshot)
      end

      private def draw(picture) = album.refuse(tab.draw(reel(picture)))

      private def reel(picture) = paper.reel(album.art(picture))
    end
    private_constant :Sheet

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
