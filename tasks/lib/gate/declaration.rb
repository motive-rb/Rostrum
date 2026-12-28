# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbs"

module Gate
  class Declaration < Data.define(:outer, :node)
    def self.in(source) = names("", RBS::Parser.parse_signature(source)[2])

    def self.names(outer, nodes) = nodes.flat_map { new(outer, it).names }

    def names = case node
    when RBS::AST::Declarations::Module, RBS::AST::Declarations::Class then nest
    when RBS::AST::Declarations::Constant then [name]
    else []
    end

    private def nest = [name, *Declaration.names(name, node.members)]

    private def name = full.delete_prefix("::")

    private def full = written.start_with?("::") ? written : "#{outer}::#{written}"

    private def written = node.name.to_s
  end
end
