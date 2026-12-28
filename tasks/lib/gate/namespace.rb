# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  class Namespace < Data.define(:name, :value)
    def self.top = new("", Object)

    def under(child) = value.constants(false).include?(child) ? member(child) : []

    def members = value.constants(false).flat_map { member(it) }

    private def member(child) = Namespace.new(full(child), value.const_get(child)).names

    private def full(child) = name.empty? ? child.to_s : "#{name}::#{child}"

    protected def names = [name, *(nest? ? members : [])]

    private def nest? = value.is_a?(Module) && true_name == name

    private def true_name = Module.instance_method(:name).bind_call(value)
  end
end
