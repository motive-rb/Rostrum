# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Marks < Data.define(:each)
      def self.of(picture, tracer) = new(Surveyor.new([], tracer, Setting::FRAME).tap { picture.draw(it) }.marks)

      def outlines = each.map(&:outline)
    end
  end
end
