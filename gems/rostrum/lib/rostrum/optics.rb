# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[weights trio table root levels].each { require_relative "optics/#{it}" }
%w[light amounts seen search fade glare opacity mixture].each { require_relative "optics/#{it}" }

module Rostrum
  private_constant :Optics
end
