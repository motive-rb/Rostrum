# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    module Tracer
      SQUARE = Path.new(commands: [[:move, 0.0, 0.0], [:line, 1.0, 0.0], [:line, 1.0, 1.0], [:line, 0.0, 1.0], [:close]])

      module_function def rect(rect) = rect.to_a.then { |left, top, width, height| Trace.of(SQUARE, Matrix.new(width, 0.0, 0.0, height, left, top)).placed }

      module_function def box(upright) = Rect.new(upright.x, upright.y, upright.width, upright.height)

      module_function def path(path) = path

      module_function def words(words) = raise(ArgumentError, "Words can't say what their outlines are, since the camera has the font: put a Rostrum::Path of the letters in place of the words #{words.text.inspect}")

      module_function def image(_image) = nil
    end
  end
end
