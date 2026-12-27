# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# RDoc and Conveyance read only what a .document lists in its folder. Alibi
# reads what is in a file, so it can't ban an empty .document, which lists
# nothing.
class DocumentTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # Only the files that Git lists: a bundle in vendor/, which .gitignore leaves
  # out, holds gems that have .document files of their own.
  def test_no_document_file_keeps_code_from_rdoc_and_conveyance = assert_empty IO.popen(%w[git ls-files -z --cached --others --exclude-standard -- .document */.document], chdir: ROOT, &:read).split("\0")
end
