# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum-projector's, which is all that a release
# promises.
class PublicNamesTest < Minitest::Test
  def test_the_meter_is_the_one_class_inside_the_projector = assert_equal [:Meter], Rostrum::Projector.constants

  def test_the_meter_has_no_constant = assert_empty Rostrum::Projector::Meter.constants(false)
end
