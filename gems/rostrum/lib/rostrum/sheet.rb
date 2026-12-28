# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Sheet < Data.define(:stage, :pictures)
    GRAY = Look.new(fill: Color.new(red: 128, green: 128, blue: 128))

    def picture = Group.new(pictures: [Styled.new(GRAY, edges), shrunk])

    private def shrunk = grid.layout.shrunk(frames)

    private def frames = pictures.map { Styled.new(window, on_stage(it)) }

    private def on_stage(picture) = Group.new(pictures: [stage.backdrop, picture])

    private def window = Look.new(effects: [Clip.new(edges)])

    private def grid = Grid.new(edges, pictures.size)

    private def edges = stage.whole
  end
  private_constant :Sheet
end

%w[sheet/span sheet/grid sheet/layout].each { require_relative it }
