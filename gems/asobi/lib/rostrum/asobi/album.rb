# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"

module Rostrum
  module Asobi
    class Album
      def initialize(page)
        FileUtils.mkdir_p(File.join(page, "assets"))
        @page = page
        @images = {}
      end

      def art(picture)
        before = @images
        @images = {}
        Writer.new(images: self).art(picture).tap { drop(before) }
      end

      def write(image)
        plate = Plate.of(image.png).beside(@page)
        @images[plate.src.to_s] = image
        Images.shown(image, plate)
      end

      def refuse(unread) = unread.each { |name| raise ArgumentError, "Chrome can't read the image #{Album.place(@images.fetch(name))}" }

      def self.place(image) = "at #{image.x}, #{image.y}, #{image.width} wide and #{image.height} tall"

      private def drop(before) = FileUtils.rm_f(paths(before.keys - @images.keys))

      private def paths(names) = names.map { File.join(@page, it) }
    end
  end
end
