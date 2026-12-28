# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Look < Kept.define(:fill, :stroke, :stroke_width, :opacity, :effects, :blend)
    PAINT = Ractor.make_shareable(Slot.one_of("a Rostrum::Color, :none, or nil", Color, :none, NilClass))
    EFFECTS = Ractor.make_shareable(Slot::List.new("an Array of effects", Slot.one_of("a Shadow or a Clip", Effect)))
    SLOTS = Kept.shared({
      fill: PAINT,
      stroke: PAINT,
      stroke_width: Slot.optional_number,
      opacity: Slot.optional_number,
      effects: EFFECTS,
      blend: Slot.one_of(":multiply, :add, or nil", :multiply, :add, NilClass),
    })
    NOTHING = members.to_h { [it, nil] }.freeze
    private_constant :PAINT, :EFFECTS, :SLOTS, :NOTHING

    def initialize(effects: [], **others) = super(**NOTHING.merge(others, effects:))

    def paints = { fill:, stroke:, stroke_width: }

    def inside(around) = with(**around.paints.merge(paints.compact))

    def apply(layer)
      layer.fade(opacity) if opacity
      finish(layer)
    end

    def layer? = [opacity, blend, *effects].any?

    def fills? = fill.is_a?(Color)

    def strokes? = stroke.is_a?(Color)

    private def finish(layer)
      effects.each { it.apply(layer) }
      layer.blend(blend) if blend
    end

    private def slots = SLOTS
  end

  class Shadow < Kept.define(:right, :down, :blur, :color, :opacity)
    include Effect

    SLOTS = Kept.shared({ right: Slot.number, down: Slot.number, blur: Slot.number, color: Slot.one_of("a Rostrum::Color", Color), opacity: Slot.number })
    private_constant :SLOTS

    def initialize(color:, right: 0.0, down: 0.0, blur: 0.0, opacity: 1.0) = super

    def apply(layer) = layer.shadow(self)

    private def slots = SLOTS
  end

  class Clip < Kept.define(:window)
    include Effect

    SLOTS = Kept.shared({ window: Slot.picture })
    private_constant :SLOTS

    def apply(layer) = layer.clip(self)

    private def slots = SLOTS
  end
  Look::AROUND = Look.new(fill: Color::BLACK, stroke: :none, stroke_width: 1.0)
end
