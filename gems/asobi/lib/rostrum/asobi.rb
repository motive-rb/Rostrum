# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asobi"
require "rostrum"
%w[look_drawing font_tags word_lines plate paints font_names shapes images texts matrices effects layers blending looks dressing photos reader writer paper inset loop page inheritance pipes chrome tab album sheet specimen ruler camera film_song screening].each { require_relative "asobi/#{it}" }
