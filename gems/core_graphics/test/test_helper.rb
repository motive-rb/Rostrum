# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Poka-Yoke Mutation loads this file before the tests, which don't load Minitest
# themselves: in the gate, tasks/run_tests.rb has loaded it.
require "minitest"
require "rostrum/core_graphics"
require_relative "stand_in/step"
