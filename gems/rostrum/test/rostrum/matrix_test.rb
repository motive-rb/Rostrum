# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class MatrixTest < Minitest::Test
  include Rostrum

  MIDDLE = [960, 540].freeze
  SKEWED = Matrix.new(2.0, 1.0, -0.5, 3.0, 40.0, -7.0)

  def test_a_quarter_turn_is_clockwise_on_the_frame = assert_equal [[0.0, 1.0], [-1.0, 0.0]], [goes(Matrix.rotation(90), 1, 0), goes(Matrix.rotation(90), 0, 1)]

  def test_quarter_turns_are_exact_however_many = assert_equal [Matrix.new(-1, 0, 0, -1, 0, 0), Matrix.new(0, -1, 1, 0, 0, 0), Matrix.new(1, 0, 0, 1, 0, 0)], [180, -90, 720.0].map { Matrix.rotation(it) }

  def test_a_turn_is_in_degrees = assert_goes([Math.sqrt(3) / 2, 0.5], Matrix.rotation(30), 1, 0)

  def test_a_turn_the_other_way_undoes_it = assert_near Matrix.new(1, 0, 0, 1, 0, 0), Matrix.rotation(-30, about: MIDDLE) * Matrix.rotation(30, about: MIDDLE)

  def test_a_turn_leaves_the_point_it_is_about_where_it_is
    assert_goes([960, 540], Matrix.rotation(30, about: MIDDLE), 960, 540)
    assert_equal [960.0, 640.0], goes(Matrix.rotation(90, about: MIDDLE), 1060, 540)
  end

  def test_a_scale_makes_every_length_as_many_times_as_long = assert_equal [Matrix.new(2, 0, 0, 2, 0, 0), 2.0], Matrix.scale(2.0).then { [it, it.stretch] }

  def test_a_scale_leaves_the_point_it_is_about_where_it_is = assert_equal [[960.0, 540.0], [980.0, 540.0]], Matrix.scale(2.0, about: MIDDLE).then { [goes(it, 960, 540), goes(it, 970, 540)] }

  def test_a_shape_can_be_turned_about_its_middle = assert_equal [20.0, 15.0], goes(Matrix.rotation(90, about: Rect.new(10, 10, 10, 10).middle), 15, 10)

  def test_a_product_does_its_second_matrix_first
    grown_then_moved = Matrix.translation(10, 0) * Matrix.scale(2.0)

    assert_equal [16.0, 8.0], goes(grown_then_moved, 3, 4)
    assert_equal [26.0, 8.0], goes(Matrix.scale(2.0) * Matrix.translation(10, 0), 3, 4)
  end

  def test_a_product_is_the_one_matrix_inside_the_other = [[0, 0], [1, 0], [0, 1], [30, -20]].each { |point| assert_goes(goes(SKEWED, *goes(Matrix.rotation(30), *point)), SKEWED * Matrix.rotation(30), *point) }

  def test_an_inverse_undoes_its_matrix = [[SKEWED.inverse, SKEWED], [SKEWED, SKEWED.inverse]].each { |left, right| assert_near Matrix.new(1, 0, 0, 1, 0, 0), left * right }

  def test_a_matrix_that_makes_everything_tiny_has_an_inverse = assert_in_delta 1.0, Matrix.scale(1e-9).inverse.a / 1e9

  def test_a_matrix_that_flattens_everything_has_no_inverse
    thirty = Matrix.rotation(30)
    line = Matrix.new(1, 0, 0, 0, 5, 5)

    [Matrix.scale(0), line, thirty * line, thirty * line * Matrix.rotation(50), Matrix.new(0, 0, 2, 3, 0, 0)].each do |flat|
      assert_refused("flattens everything onto a line or a point") { flat.inverse }
    end
  end

  def test_only_a_matrix_multiplies_a_matrix = assert_refused("Matrix's * takes a Rostrum::Matrix, not 2.0; Rostrum::Matrix.of makes one") { SKEWED * 2.0 }

  def test_a_turn_and_a_scale_take_numbers
    assert_refused("Matrix.rotation takes a real number, not a String") { Matrix.rotation("30") }
    assert_refused("Matrix.scale takes a real number, not nil") { Matrix.scale(nil) }
    assert_refused("takes a real number, not a String") { Matrix.scale(2, about: %w[1 2]) }
  end

  # Where +matrix+ puts a point, as the type's documentation says it.
  private def goes(matrix, x, y) = [(matrix.a * x) + (matrix.c * y) + matrix.e, (matrix.b * x) + (matrix.d * y) + matrix.f]

  private def assert_goes(expected, matrix, x, y) = expected.zip(goes(matrix, x, y)).each { |wanted, found| assert_in_delta wanted, found, 1e-9 }

  private def assert_near(expected, matrix) = expected.to_a.zip(matrix.to_a).each { |wanted, found| assert_in_delta wanted, found, 1e-9 }

  private def assert_refused(said, &) = assert_includes(assert_raises(ArgumentError, &).message, said)
end
