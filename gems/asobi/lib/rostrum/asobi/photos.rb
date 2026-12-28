# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Photos < Data.define(:fill, :stroke)
      def initialize(fill: ::Asobi::Drawing::DEFAULTS[:fill], stroke: ::Asobi::Drawing::DEFAULTS[:stroke]) = super

      def inside(style) = with(**style.slice(:fill, :stroke))

      def read(...) = Photo.new(Images.read(...), own?, lined?).picture

      private def own? = fill == ::Asobi::Style::OWN

      private def lined? = stroke != "none"
    end
    private_constant :Photos

    class Photo < Data.define(:image, :own, :lined)
      def picture = lined ? Rostrum::Group.new(pictures: [shown, edges]) : shown

      private def shown = own ? image : shape

      private def shape = Rostrum::Styled.new(Rostrum::Look.new(stroke: :none, effects: [Rostrum::Clip.new(image)]), frame)

      private def edges = Rostrum::Styled.new(Rostrum::Look.new(fill: :none), frame)

      private def frame = Rects.read(*image.to_h.except(:png).values)
    end
    private_constant :Photo
  end
end
