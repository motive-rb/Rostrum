# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Effects
      KINDS = { "shadow" => :shadow, "clip" => :clip }.freeze

      module_function def read(entries) = Array(entries).map { effect(it) }

      module_function def effect(entry) = __send__(KINDS.fetch(entry[:effect]) { raise Unsupported, "the effect #{it}" }, entry)

      module_function def shadow(entry) = Rostrum::Shadow.new(**entry.slice(:right, :down, :blur, :opacity), color: Paints.shade(entry[:color]))

      module_function def clip(entry) = Rostrum::Clip.new(Reader.picture(entry[:window]))

      module_function def entry(effect, writer) = effect.is_a?(Rostrum::Clip) ? [:clip, writer.art(effect.window)] : [:shadow, shadow_style(effect)]

      module_function def shadow_style(shadow) = shadow.to_h.merge(color: Paints.css(shadow.color))
    end
    private_constant :Effects
  end
end
