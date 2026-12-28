# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Images
      module_function def write(image) = shown(image, Plate.inside(image.png))

      module_function def shown(image, plate) = Matrices.moved(image.middle, plate.art(image.width, image.height))

      module_function def place(image) = "the image at #{image.x}, #{image.y}, #{image.width} wide and #{image.height} tall"

      module_function def read(file, width, height) = Rostrum::Image.new(png: png(file), x: width / -2.0, y: height / -2.0, width:, height:)

      module_function def png(file) = (file.kind == :png) ? file.data : raise(Unsupported, "#{file.name}, which isn't a PNG file")
    end
    private_constant :Images
  end
end
