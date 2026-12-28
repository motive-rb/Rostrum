# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Circle < Data.define(:radius)
      def to(points) = Circle.new([radius, Ways.far(points)].max)

      def holds?(points) = !(beyond(points) > Ways.hair(points))

      private def beyond(points) = Ways.far(points) - radius
    end
  end
end
