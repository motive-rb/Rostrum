# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Trace < Data.define(:path, :slant)
      def self.of(path, matrix) = new(path, Slant.of(matrix))

      def placed = path.with(commands: steps.map { |name, points| [name, *points.flat_map(&:rect)] })

      def steps = path.commands.map { Step.of(it).under(slant) }
    end
  end
end
