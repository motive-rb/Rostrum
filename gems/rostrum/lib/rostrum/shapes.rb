# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Upright
    def middle = [across, along]

    private def across = x + (width / 2.0)

    private def along = y + (height / 2.0)
  end
  private_constant :Upright

  class Rect < Kept.define(:x, :y, :width, :height)
    include Upright
    include Drawable

    SLOTS = Kept.shared(members.to_h { [it, Slot.number] })
    private_constant :SLOTS

    def draw(painter) = painter.rect(self)

    def to_a = [x, y, width, height]

    private def slots = SLOTS
  end

  class Path < Kept.define(:commands, :fill_rule)
    include Drawable

    SLOTS = Kept.shared({ commands: Steps, fill_rule: Slot.one_of(":nonzero or :evenodd", :nonzero, :evenodd) })
    private_constant :SLOTS

    def self.of(shape) = shape.is_a?(Path) ? shape : new(commands: HandedOver.new(shape, "A path takes a shape with commands").member(:commands))

    def initialize(commands:, fill_rule: :nonzero) = super

    def draw(painter) = painter.path(self)

    private def slots = SLOTS
  end

  class Words < Kept.define(:text, :font, :x, :y)
    include Drawable

    SLOTS = Kept.shared({ text: Slot.text, font: Slot.one_of("a Rostrum::Font", Font), x: Slot.number, y: Slot.number })
    private_constant :SLOTS

    def draw(painter) = painter.words(self)

    private def slots = SLOTS
  end

  class Image < Kept.define(:png, :x, :y, :width, :height)
    include Upright
    include Drawable

    SLOTS = Kept.shared({ png: Slot.bytes, x: Slot.number, y: Slot.number, width: Slot.number, height: Slot.number })
    private_constant :SLOTS

    def self.of(*pixels, **place)
      image = self #: untyped
      image.new(**Pixels.of(*pixels).image_members, **place)
    end

    def draw(painter) = painter.image(self)

    private def slots = SLOTS
  end
end
