# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Loop < Data.define(:paper, :arts)
      def self.of(film) = new(Paper.new(film.stage), written(clickable(film)))

      def self.clickable(film) = film.pictures.map { Rostrum::Group.new(pictures: [film.stage.backdrop, it]) }

      def self.written(pictures)
        writer = Writer.new(images: Inset.new)
        pictures.each_with_index.map { |picture, number| Undrawable.in_frame(number) { writer.art(picture) } }.to_a
      end

      def frames = arts.size

      def screened = yield(motion.when_clicked, { **paper.setting, controls: true })

      def motion = ::Asobi::Circle.new(r: 1.0).animate(frames.fdiv(Page::FPS)) { |_, position| art_at(position) }

      def art_at(position) = paper.centered(arts.fetch(index(position)))

      def index(position) = (position * frames).round
    end
    private_constant :Loop
  end
end
