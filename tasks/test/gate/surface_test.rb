# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "gate/surface"

module Shop
  class Till
    FLOAT = 100
    COINS = [1, 2].freeze
    private_constant :COINS
  end

  class Drawer
  end

  # A second name for a class is no nest to walk into.
  Register = Till
  private_constant :Drawer
end

class SurfaceTest < Minitest::Test
  TILL = "module Shop\n  class Till\n    FLOAT: Integer\n  end\n  Register: singleton(Till)\nend\n"
  DRAWER = "module Shop\n  class Drawer\n  end\nend\n"

  def test_public_names_outside_the_folder_and_private_ones_inside_are_right = assert_empty faults("sig/till.rbs" => TILL, "sig/_internal/drawer.rbs" => DRAWER)

  def test_a_private_class_outside_the_folder_is_a_fault = assert_equal ["sig/drawer.rbs: Shop::Drawer is private, so its signature belongs under sig/_internal/"], faults("sig/till.rbs" => TILL, "sig/drawer.rbs" => DRAWER)

  def test_a_private_constant_of_a_public_class_is_a_fault_too = assert_equal ["sig/coins.rbs: Shop::Till::COINS is private, so its signature belongs under sig/_internal/"], faults("sig/till.rbs" => TILL, "sig/coins.rbs" => "Shop::Till::COINS: Array[Integer]\n")

  def test_a_public_name_declared_only_inside_the_folder_is_a_fault = assert_equal ["Shop::Till::FLOAT is public, and no signature outside sig/_internal/ declares it"], faults("sig/till.rbs" => "module Shop\n  class Till\n  end\n  Register: untyped\nend\n", "sig/_internal/till.rbs" => TILL)

  def test_what_stands_in_for_code_that_isnt_loaded_is_passed_over = assert_empty faults("sig/till.rbs" => TILL, "sig/others.rbs" => "module Elsewhere\nend\nmodule Shop\n  interface _Coin\n  end\n  type pence = Integer\nend\n")

  def test_what_another_folder_defines_isnt_this_gems_to_declare = assert_empty Gate::Surface.new(home: "/nowhere/", signatures: { "sig/shop.rbs" => "module Shop\nend\n" }).faults

  def test_a_name_written_from_the_top_counts_too = assert_equal ["sig/drawer.rbs: Shop::Drawer is private, so its signature belongs under sig/_internal/"], faults("sig/till.rbs" => TILL, "sig/drawer.rbs" => "module Shop\n  class ::Shop::Drawer\n  end\nend\n")

  private def faults(signatures) = Gate::Surface.new(home: __FILE__, signatures:).faults
end
