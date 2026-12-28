# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Survey
    class Around < Data.define(:look, :matrix)
      def put_on(worn) = Wearing.new(worn, matrix).tap { look.apply(it) }.look
    end
  end
end
