# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Matrix
    CORNER = [0.0, 0.0].freeze #: [Float, Float]
    DEGREE = Math::PI / 180
    private_constant :CORNER, :DEGREE

    def self.of(matrix) = new(*HandedOver.new(matrix, "A matrix takes something with a to f").numbers(members))

    def self.translation(right, down) = new(a: 1.0, b: 0.0, c: 0.0, d: 1.0, e: right, f: down)

    def self.rotation(degrees, about: CORNER) = similar(turned(Slot.number.keep(degrees) { "Matrix.rotation" }), about)

    def self.scale(times, about: CORNER) = similar(Complex(Slot.number.keep(times) { "Matrix.scale" }, 0.0), about)

    def self.turned(degrees)
      # In radians a quarter isn't exact, so its sine and cosine wouldn't be
      # quite 1 and 0. Whole quarters are turned apart from the rest.
      quarters, rest = degrees.divmod(90)
      Complex.polar(1.0, rest * DEGREE) * (1i ** quarters)
    end

    def self.similar(right, about)
      across, along = about
      Survey::Slant.alike(right, Survey::Slant.of(translation(across, along)).corner).matrix
    end
    private_class_method :turned, :similar
  end
end
