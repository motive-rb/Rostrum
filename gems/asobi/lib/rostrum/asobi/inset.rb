# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Inset
      LIMIT = ::Asobi::Canvas::MAX_CHARS
      ADVICE = "Shoot the film with a camera, which holds the images of one frame at a time, or make its images smaller"

      def initialize
        @plates = {}
        @size = 0
      end

      def write(image) = Images.shown(image, @plates[image.png] ||= plate(image))

      def self.megabytes(size) = "#{(size * 0.75 / 1_000_000).round(1)} MB"

      private def plate(image) = Plate.inside(image.png).tap { hold(it.src, image) }

      private def hold(address, image)
        @size += address.to_s.size
        raise ArgumentError, full(image) if @size > LIMIT
      end

      private def full(image) = "a page of asobi's player holds #{Inset.megabytes(LIMIT)} of a film's images, and #{Images.place(image)} makes them #{Inset.megabytes(@size)}. #{ADVICE}"
    end
    private_constant :Inset
  end
end
