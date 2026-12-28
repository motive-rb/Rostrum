# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A file's signature is in sig/, or, for what nobody outside the gem can name,
# in sig/_internal/. A file can have both.
class HasSignature < CrossLint::Rule
  def check(artifact)
    signature = artifact.piece("signature")
    return [] if signature.exist? || artifact.piece("internal-signature").exist?

    [violation(artifact, "no signature in #{signature.path}, or under sig/_internal/")]
  end
end
