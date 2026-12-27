# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Shapes and matrices as another gem makes them, handed to Rostrum.
class HandedOverTest < Minitest::Test
  include Rostrum

  Shape = Data.define(:commands)
  Transform = Data.define(:a, :b, :c, :d, :e, :f)
  Short = Data.define(:a, :b, :c, :d)

  # A shape whose commands fail with a NoMethodError of their own.
  class Faulty
    def commands = nil.fetch
  end

  STEPS = [[:move, 0, 0], [:line, 1, 0], [:cubic, 0, 1, 1, 0, 1, 1], [:close]].freeze

  def test_another_gems_shape_becomes_a_path = assert_equal [Path.new(commands: STEPS), :nonzero], Path.of(Shape.new(STEPS)).then { [it, it.fill_rule] }

  def test_a_path_is_a_copy_of_its_own
    steps = [[:move, 0, 0]]
    path = Path.of(Shape.new(steps))
    steps.first << 1
    steps << [:close]

    assert_equal [[:move, 0.0, 0.0]], path.commands
  end

  def test_a_rostrum_path_keeps_its_fill_rule = Path.new(commands: STEPS, fill_rule: :evenodd).then { assert_same it, Path.of(it) }

  def test_a_shape_without_commands_is_refused = assert_refused("Integer lacks commands") { Path.of(1) }

  def test_a_fault_inside_another_gems_shape_is_left_as_it_is = assert_raises(NoMethodError) { Path.of(Faulty.new) }

  def test_commands_that_are_no_array_are_refused = assert_refused("an Array of commands, not a NilClass") { Path.of(Shape.new(nil)) }

  [[:quad, 1, 2, 3, 4], [:line, 1], [:line, 1, 2, 3], [:close, 1], [:move, 1, nil], [:move, 1, "2"], [:move, 1, Complex(1, 1)], [], :close].each do |step|
    define_method(:"test_the_step_#{step.inspect}_is_refused") { assert_refused("command 1 is #{step.inspect}") { Path.of(Shape.new([[:move, 0, 0], step])) } }
  end

  def test_another_gems_matrix_becomes_a_matrix = assert_equal Matrix.new(1, 2, 3, 4, 5, 6), Matrix.of(Transform.new(1, 2r, 3.0, 4, 5, 6))

  def test_a_matrix_that_lacks_a_member_is_refused_by_its_name = assert_refused("Short lacks e") { Matrix.of(Short.new(1, 0, 0, 1)) }

  def test_a_member_that_is_no_number_is_refused_by_its_name = assert_refused("its b isn't a number") { Matrix.of(Transform.new(1, nil, 0, 1, "0", 0)) }

  private def assert_refused(said, &) = assert_includes(assert_raises(ArgumentError, &).message, said)
end
