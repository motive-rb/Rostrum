# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asobi"
require "rostrum"
%w[image_drawing look_drawing font_tags paints font_names shapes images texts matrices effects layers blending looks dressing reader writer paper loop page inheritance pipes chrome tab sheet specimen ruler camera film_song screening].each { require_relative "asobi/#{it}" }
