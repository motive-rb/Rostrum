# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What someone can name of rostrum-asobi's, which is all that a release promises.
class PublicNamesTest < Minitest::Test
  def test_the_modules_of_the_gem_are_these_alone = assert_equal %i[Camera Looks Matrices Paints Paths Reader Rects Screening Undrawable Unsupported Writer], Rostrum::Asobi.constants.sort

  def test_none_of_them_has_a_constant = Rostrum::Asobi.constants.each { assert_empty Rostrum::Asobi.const_get(it).constants(false), it.to_s }

  def test_of_what_it_adds_to_asobi_an_error_alone_can_be_named
    assert_equal [:Moved], ::Asobi::Edits.constants
    refute_includes ::Asobi.constants, :FontTags
  end
end
