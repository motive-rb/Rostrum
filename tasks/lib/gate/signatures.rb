# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  class Signatures < Data.define(:root, :folder)
    INTERNAL = "_internal"

    def hidden? = File.directory?(File.join(root, folder, INTERNAL))

    def public_files = files.reject { it.start_with?(File.join(folder, INTERNAL, "")) }.sort

    def files = Dir.glob(File.join(folder, "**/*.rbs"), base: root)
  end
end
