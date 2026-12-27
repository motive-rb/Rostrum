# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  # Raw pixels, as a Frame holds them, on their way into an Image.
  class Pixels < Kept.define(:width, :height, :bytes)
    SLOTS = { width: Slot.side, height: Slot.side, bytes: Slot.bytes }.freeze
    private_constant :SLOTS

    def self.of(*given) = given.one? ? handed(given.first) : new(*given)

    def self.handed(shape) = new(*HandedOver.new(shape, "An image takes pixels with a width, a height, and bytes").members(members))
    private_class_method :handed

    def initialize(width:, height:, bytes:)
      super
      whole
    end

    def image_members = { png: Png.new(self).file, width:, height: }

    def rows = bytes.unpack("a#{stride}" * height)

    private def stride = width * 4

    private def size = stride * height

    private def whole = bytes.bytesize == size || raise(ArgumentError, mismatch)

    private def mismatch = "#{width} by #{height} pixels are #{size} bytes, and these are #{bytes.bytesize}"

    private def slots = SLOTS

    private def place(name) = "An image's #{name} in pixels"
  end
  private_constant :Pixels
end
