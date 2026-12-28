# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rostrum"
require_relative "lota/tracking"
%w[outline fineness outlines curve pictures way slant transforms side triangle fan inside line stencil pen typeface face placing cast shelf cel easel blur umbra layer words brush studio painter sheet camera].each { require_relative "lota/#{it}" }
