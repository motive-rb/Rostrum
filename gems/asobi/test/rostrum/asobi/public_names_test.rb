# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum-asobi's, which is all that a release promises.
class PublicNamesTest < Minitest::Test
  def test_the_modules_of_the_gem_are_these_alone = assert_equal %i[Camera Looks Matrices Moved Paints Paths Reader Rects Screening Undrawable Unsupported Writer], Rostrum::Asobi.constants.sort

  def test_none_of_them_has_a_constant = Rostrum::Asobi.constants.each { assert_empty Rostrum::Asobi.const_get(it).constants(false), it.to_s }

  def test_it_adds_no_name_to_asobi = assert_empty(::Asobi.constants(false).select { ::Asobi.const_source_location(it)&.first.to_s.include?("/gems/asobi/lib/") })
end
