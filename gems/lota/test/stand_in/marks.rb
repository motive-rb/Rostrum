# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lota"

# What some calls to Lota::Graphics draw. Each mark is the canvas it is on, by a
# number, the frame's 0; what it is, a shape's mode, a word, a file's name, or
# another canvas's number; and, for a canvas, how it is laid there: the way of
# its blur, as far as the blur's deviation in pixels, the blend, the color, and
# the place, each left out where it is whole, unmoved, and over what is there.
# What only marks the stencil buffer draws nothing, and the polygons painted
# through it are one shape.
class Marks
  State = Struct.new(:on, :color, :blend, :blur, :stencil)
  USUAL = { blur: nil, blend: nil, color: [1.0] * 4, at: [0.0, 0.0] }.freeze

  def self.of(calls) = new.then { |marks| calls.filter_map { |name, *values| marks.public_send(name, *values) } }

  def initialize
    @canvases = {}.compare_by_identity
    @state = State.new(0)
    @saved = []
    @sent = {}
  end

  def push(kind = :transform) = @saved.push([kind, @state.dup]) && nil

  def pop
    kind, state = @saved.pop
    @state = state if kind == :all
    nil
  end

  def set_canvas(canvas, _with) = (@state.on = number(canvas)) && nil

  def stencil_state=(state)
    @state.stencil = state.first
  end

  def color=(color)
    @state.color = color
  end

  def blend_mode=(_mode)
    @state.blend = nil
  end

  def blend_state=(state)
    @state.blend = state
  end

  def shader=(_shader)
    @state.blur = @sent.dup
  end

  def public_send(name, *) = respond_to?(name) ? [super].grep(Array).find { !name.end_with?("=") } : nil

  def send(name, value) = @sent.store(name, value) && nil

  def polygon(mode, _points)
    return [@state.on, mode] unless @state.stencil
    return unless @state.stencil == :zero

    @state.stencil = :painted
    [@state.on, mode]
  end

  def print(text, *) = [@state.on, text]

  def draw(drawn, left, top, *) = [@state.on, *(drawn.is_a?(StandInLota::Canvas) ? [number(drawn), laid(drawn, [left, top])] : drawn.data.first)]

  private def number(canvas) = @canvases[canvas] ||= @canvases.size + 1

  private def laid(canvas, at) = { blur: way(canvas), blend: @state.blend, color: @state.color, at: }.reject { |name, how| USUAL.fetch(name) == how }

  # The shader takes a pixel along the way as shares of the canvas, and how far.
  private def way(canvas)
    blur = @state.blur or return

    across, down, far = blur.fetch("way")
    [across * canvas.width * far, down * canvas.height * far]
  end
end
