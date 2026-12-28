# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum-core_graphics's, which is all that a release
# promises.
class PublicNamesTest < Minitest::Test
  CLASSES = %i[Bitmap Brush Camera Canvas Painter Type Umbra].freeze

  def test_the_classes_of_the_gem_are_these_alone = assert_equal CLASSES, Rostrum::CoreGraphics.constants.sort

  def test_none_of_them_has_a_constant = CLASSES.each { assert_empty Rostrum::CoreGraphics.const_get(it).constants(false), it.to_s }
end
