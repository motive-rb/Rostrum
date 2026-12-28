# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Around
      def initialize(look, matrix, tracer)
        @look = look
        @matrix = matrix
        @tracer = tracer
        windows = {} #: Hash[Clip, Array[Box]]
        @windows = windows.compare_by_identity
      end

      def put_on(worn) = Wearing.new(worn, @matrix).tap { @look.apply(it) }.look

      def reach(box) = Reach.new(box, self).tap { @look.apply(it) }.box

      def cast(shadow) = Cast.new(shadow, Slant.of(@matrix))

      def windows(clip) = @windows[clip] ||= Marks.of(Placed.new(@matrix, clip.window), @tracer).boxes
    end
  end
end
