# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[kept handed_over png pixels step steps color ways slant undoing matrix matrix/factories font metrics look shapes arrangements stage film encoder print].each { require_relative "rostrum/#{it}" }
