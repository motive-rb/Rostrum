# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Mark < Data.define(:path, :setting)
      def outline = Styled.new(setting.worn, trace.placed)

      private def trace = Trace.of(path, setting.matrix)
    end
  end
end
