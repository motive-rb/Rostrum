# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[kept handed_over png pixels step steps color optics matrix matrix/factories font metrics look shapes arrangements survey stage film ffmpeg encoder recording print].each { require_relative "rostrum/#{it}" }
