# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum-lota's, which is all that a release promises.
class PublicNamesTest < Minitest::Test
  def test_the_camera_is_the_one_class_of_the_gem = assert_equal [:Camera], Rostrum::Lota.constants

  def test_the_camera_has_no_constant = assert_empty Rostrum::Lota::Camera.constants(false)
end
