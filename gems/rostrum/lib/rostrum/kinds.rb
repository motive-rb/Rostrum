# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Drawable
    def outlines = Survey::Marks.of(self, Survey::Tracer).outlines

    def bounds(ruler: nil) = Survey::Marks.of(self, Survey::Measurer.new(ruler)).bounds

    def moved_since(earlier, ruler: nil)
      tracer = Survey::Measurer.new(ruler)
      before = Slot.picture.keep(earlier) { "moved_since" }
      Survey::Marks.of(self, tracer).moved_since(Survey::Marks.of(before, tracer))
    end
  end

  module Effect; end
  private_constant :Drawable, :Effect
end
