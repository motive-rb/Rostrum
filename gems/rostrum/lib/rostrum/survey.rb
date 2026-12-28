# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[ways undoing slant].each { require_relative "survey/#{it}" }

module Rostrum
  private_constant :Survey
end
