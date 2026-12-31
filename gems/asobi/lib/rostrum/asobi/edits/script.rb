# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../moved"

module Rostrum
  module Asobi
    module Edits
      class Script < Data.define(:name, :text)
        def edited(edits)
          script = self #: Script
          edits.reduce(script) { |edited, (old, new)| edited.edit(old, new) }.text
        end

        def edit(old, new) = once?(old) ? replaced(old, new) : raise(Moved.new(name, old))

        def replaced(old, new) = with(text: text.sub(old) { new })

        def once?(old) = text.scan(old).size == 1
      end
      private_constant :Script
    end
    private_constant :Edits
  end
end
