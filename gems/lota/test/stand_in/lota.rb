# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Lota, which draws only in a game's window: modules that keep
# each call to Lota::Graphics, by name and arguments, and answer the few
# whose answers the camera reads.
module StandInLota
  Font = Data.define(:data, :size, :dpi_scale) do
    # Ten pixels a letter, and "A" and "V" kerned three closer.
    def width(text) = (10.0 * text.size) - (3.0 * text.scan("AV").size)
    def ascent = 37
    def descent = -9
  end
  # What Lota::Font::Rasterizer answers: a glyph whose top is three quarters
  # of its size, in pixels at the DPI scale, above the baseline.
  Rasterizer = Data.define(:data, :size, :dpiscale) do
    def glyph_data(text) = Glyph.new(text, [2, (size * dpiscale * 0.75).to_i])
  end
  Glyph = Data.define(:text, :bearing)
  # Equal to any other of the same file, whatever calls it is noted in.
  Picture = Data.define(:data, :calls) do
    def initialize(data:, calls: []) = super

    def width = 4.0
    def height = 2.0

    def ==(other) = data == other.data

    def release = calls << [:release, data]
  end
  Pixels = Data.define(:string)
  # A canvas, its options in a Hash after its size, as Lota takes them.
  Canvas = Struct.new(:width, :height, :options)
  Transform = Struct.new(:matrix)
  # The matrix drawing goes under, as [a, b, c, d, e, f], and those kept.
  Matrices = Struct.new(:now, :kept) do
    def push = kept.push(now)
    def pop = self.now = kept.pop
    def origin = self.now = [1.0, 0.0, 0.0, 1.0, 0.0, 0.0]
    def translate(right, down) = self.now = [*now.first(4), *point(right, down)]

    def apply_transform(transform)
      a, c, _, e, b, d, _, f = transform.matrix
      self.now = [*point(a, b, 0.0), *point(c, d, 0.0), *point(e, f)]
    end

    def point(x, y, moved = 1.0) = [0, 1].map { (now[it] * x) + (now[it + 2] * y) + (now[it + 4] * moved) }
  end

  # +dpi_scale+ is the screen's, which every font and rasterizer is made at.
  def self.new(dpi_scale: 1.0)
    calls = []
    made = []
    matrices = Matrices.new(nil, []).tap(&:origin)
    graphics = Module.new do
      define_singleton_method(:calls) { calls }
      define_singleton_method(:made) { made }
      define_singleton_method(:method_missing) { |name, *arguments, **options| (calls << [name, *arguments, *(options.empty? ? [] : [options])]) && nil }
      define_singleton_method(:respond_to_missing?) { |*| true }
      %i[push pop origin translate apply_transform].each do |name|
        define_singleton_method(name) { |*arguments| calls << [name, *arguments] and matrices.public_send(name, *arguments.grep_v(Symbol)) }
      end
      define_singleton_method(:transform_point) { |x, y| matrices.point(x, y) }
      define_singleton_method(:readback_texture) { |canvas| Pixels.new("\x7F".b * (canvas.width * canvas.height * 4)) }
    end
    graphics.const_set(:Canvas, Module.new { define_singleton_method(:new) { |*size, **options| Canvas.new(*size, options).tap { made << it } } })
    graphics.const_set(:Shader, Class.new do
      define_method(:initialize) { |code| made << code }
      define_method(:send) { |name, value| calls << [:send, name, value] }
    end)
    graphics.const_set(:Font, Module.new { define_singleton_method(:new) { |data, size| Font.new(data, size, dpi_scale).tap { made << it } } })
    graphics.const_set(:Image, Module.new { define_singleton_method(:new) { |data| Picture.new(data, calls) } })
    lota = Module.new
    lota.const_set(:Graphics, graphics)
    lota.const_set(:Filesystem, Module.new { def self.new_file_data(bytes, name) = [[name, bytes.bytesize]] })
    lota.const_set(:Font, Module.new.tap { it.const_set(:Rasterizer, Module.new { define_singleton_method(:new) { |data, size, dpiscale:| Rasterizer.new(data, size, dpiscale).tap { made << it } } }) })
    lota.const_set(:Math, Module.new.tap { it.const_set(:Transform, Transform) })
    lota
  end
end
