# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "dependencies"
require_relative "signatures"

module Gate
  class Package < Data.define(:root, :path)
    def self.all(root) = [new(root:, path: "tasks"), *Dir.glob("gems/*/", base: root).sort.map { new(root:, path: it.chomp("/")) }]

    def name = File.basename(path)

    def lib = File.join(path, "lib")

    def sig = File.join(path, "sig")

    def lib_files = Dir.glob(File.join(lib, "**/*.rb"), base: root).sort

    def documented = signatures.hidden? ? signatures.public_files : folders

    def signatures = Signatures.new(root:, folder: sig)

    def dependencies = Dependencies.new(self)

    private def folders = [lib, sig].select { folder?(it) }

    private def folder?(name) = File.directory?(File.join(root, name))
  end
end
