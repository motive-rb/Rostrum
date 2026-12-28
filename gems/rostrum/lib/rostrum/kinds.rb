# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Drawable
    def outlines = Survey::Marks.of(self, Survey::Tracer).outlines
  end

  module Effect; end
  private_constant :Drawable, :Effect
end
