# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  module GitHook
    VARIABLES = %w[GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE].to_h { [it, nil] }.freeze
  end
end
