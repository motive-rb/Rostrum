# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "namespace"

module Gate
  class Code < Data.define(:home, :tops)
    def private?(name) = !nameable.include?(name) && Object.const_defined?(name)

    def own = nameable.select { mine?(it) }

    private def mine?(name) = file(name).start_with?(home)

    private def file(name) = Array(Object.const_source_location(name)).first.to_s

    private def nameable = tops.flat_map { Namespace.top.under(it) }
  end
end
