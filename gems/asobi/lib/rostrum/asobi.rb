# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asobi"
require "rostrum"
# The option whose file comes last has its tag last in a font's names, where the gem has
# always put the weight. The gem's edits of the player come after both files, so that
# they are made last, and Edits sees what either file raises.
%w[asobi_ext/text_spacing asobi_ext/text_weight look_drawing word_lines plate paints font_names shapes images texts matrices effects layers blending looks dressing photos reader writer paper inset loop page inheritance pipes chrome tab album sheet specimen ruler camera film_song screening].each { require_relative "asobi/#{it}" }
