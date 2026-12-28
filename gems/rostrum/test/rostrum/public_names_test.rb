# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum's, which is all that a release promises.
class PublicNamesTest < Minitest::Test
  CLASSES = %i[Clip Color Encoder Film Font Frame Group Image Look Matrix Metrics Path Placed Print Recording Rect Shadow Stage Still Styled Words].freeze
  CONSTANTS = { Rostrum::Color => [:BLACK], Rostrum::Encoder => %i[AUDIO QUIET], Rostrum::Look => [:AROUND], Rostrum::Print => %i[BT709 OPTIONS], Rostrum::Still => [:OPTIONS] }.freeze

  # Another gem's tests may share the process, and add names of its own.
  def test_the_classes_of_rostrum_are_these_alone = assert_equal CLASSES, ours(Rostrum)

  def test_each_class_has_these_constants_alone = CLASSES.each { assert_equal CONSTANTS.fetch(Rostrum.const_get(it), []), ours(Rostrum.const_get(it)), it.to_s }

  private def ours(owner) = owner.constants(false).select { owner.const_source_location(it).first.to_s.include?("/gems/rostrum/lib/") }.sort
end
