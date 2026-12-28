# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Names < Data.define(:folder, :name, :moments)
      def initialize(folder:, name:, moments: nil) = super

      def wave = file("wav")

      def page = file("html")

      def video(camera) = file("mp4", camera)

      def picture(camera) = file("png", camera)

      def make_folder = FileUtils.mkdir_p(folder)

      private def file(kind, camera = nil) = File.join(folder, "#{[name, *camera, *moments].join('-')}.#{kind}")
    end
    private_constant :Names
  end
end
