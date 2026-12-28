# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Blur
      SHADER = <<~GLSL
        uniform vec3 way;

        vec4 effect(vec4 color, Image cel, vec2 at, vec2 screen) {
          int reach = int(ceil(3.0 * way.z));
          float sum = 0.0;
          float whole = 0.0;
          for (int i = -reach; i <= reach; i++) {
            float weight = exp(-0.5 * float(i * i) / max(way.z * way.z, 0.0001));
            sum += weight * Texel(cel, at + float(i) * way.xy).a;
            whole += weight;
          }
          return color * (sum / whole);
        }
      GLSL

      def initialize(graphics)
        @graphics = graphics
        @shader = graphics.const_get(:Shader).new(SHADER)
        # Lota's Shader#send gives a uniform its value, and isn't Ruby's.
        @uniform = @shader.method(:send)
      end

      def smear(cel, way, placing = Placing::WHOLE) = cel.lay(placing) { |_, canvas| along(way, canvas) }

      private def along(way, canvas)
        @uniform.call("way", [*way.unit.over(canvas.width, canvas.height), way.length])
        @graphics.shader = @shader
      end
    end
    private_constant :Blur
  end
end
