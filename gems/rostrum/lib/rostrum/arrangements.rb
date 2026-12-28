# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Placed < Kept.define(:matrix, :picture)
    include Drawable

    SLOTS = { matrix: Matrix::SLOT, picture: Slot.picture }.freeze
    private_constant :SLOTS

    def draw(painter) = painter.placed(self)

    private def slots = SLOTS
  end

  class Styled < Kept.define(:look, :picture)
    include Drawable

    SLOTS = { look: Look::SLOT, picture: Slot.picture }.freeze
    private_constant :SLOTS

    def draw(painter) = look.blend ? painter.blended(self) : painter.styled(self)

    def pictures = [picture]

    private def slots = SLOTS
  end

  class Group < Kept.define(:pictures, :look)
    include Drawable

    SLOTS = { pictures: Slot.pictures, look: Look::SLOT }.freeze
    private_constant :SLOTS

    def initialize(pictures:, look: Look.new) = super

    def draw(painter) = look.blend ? painter.blended(self) : painter.group(self)

    private def slots = SLOTS
  end
end
