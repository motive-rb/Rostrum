# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    module Seconds
      NUMBER = /\A-?(\d+\.?\d*|\.\d+)\z/

      module_function def number?(typed) = typed.match?(NUMBER)

      module_function def text(seconds) = format("%.6f", seconds).sub(/\.?0+\z/, "")

      module_function def length(film) = "the film is #{text(film.seconds)} seconds long."
    end
    private_constant :Seconds
  end
end
