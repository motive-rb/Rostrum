# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Lists the defects that the gems' tests miss: of every gem, or of those whose
# folders it is given (mise run mutation gems/lota). Poka-Yoke Mutation tries one
# gem at a time, from the gem's folder, where it writes reports/mutation/. When it
# can't finish on a gem, the others still get their turn, and then this fails.

root = File.expand_path("..", __dir__)
gems = ARGV.empty? ? Dir.glob("gems/*", base: root).sort : ARGV
finished = gems.map { system("pym", "verify", "--config-file", "../../.config/pym/config.kdl", chdir: File.join(root, it)) }
exit finished.all?
