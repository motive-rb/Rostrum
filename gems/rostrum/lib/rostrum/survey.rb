# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[ways undoing slant box box/factories disc circle curve contour contours trace ink tracer measured measurer cast wearing reach around setting mark motion surveyor marks].each { require_relative "survey/#{it}" }

module Rostrum
  private_constant :Survey
end
