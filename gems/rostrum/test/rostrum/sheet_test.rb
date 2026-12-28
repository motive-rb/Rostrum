# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Moments of a film side by side in one picture.
class SheetTest < Minitest::Test
  include Rostrum

  # A scene that is a rectangle as far right as the time.
  Slide = Data.define do
    def at(time) = Rect.new(time, 0.0, 1.0, 1.0)
  end

  STAGE = Stage.new(1920, 1080, Color.new(18, 16, 13))
  FILM = Film.new(seconds: 14.5, stage: STAGE, scene: Slide.new)
  STAGES = [[1920, 1080], [1080, 1920], [500, 500], [101, 67], [3000, 200]].map { |width, height| STAGE.with(width:, height:) }.freeze

  def test_lies_on_plain_gray = assert_equal Styled.new(Look.new(fill: Color.new(128, 128, 128)), STAGE.whole), FILM.sheet(1.0).pictures.first

  def test_is_as_large_as_the_stage = assert_equal STAGE.whole, FILM.sheet(0.5, 3, 7.25, 12).bounds

  def test_has_each_moment_in_the_order_given_on_the_stages_background
    moments = framed(FILM.sheet(7.25, 0.5, 3, 0.5)).map { it.picture.picture.pictures }

    assert_equal [7.25, 0.5, 3.0, 0.5].map { [STAGE.backdrop, Slide.new.at(it)] }, moments
  end

  def test_hides_what_is_beyond_the_frame = assert_equal [Clip.new(STAGE.whole)], framed(FILM.sheet(1.0)).first.picture.look.effects

  def test_one_moment_fills_the_sheet = assert_equal [STAGE.whole], windows(FILM.sheet(1.0))

  def test_goes_left_to_right_and_then_down
    corners = windows(FILM.sheet(*[1.0] * 4)).map { [it.x.round(1), it.y.round(1)] }

    assert_equal [[8.6, 0.0], [971.0, 0.0], [8.6, 551.0], [971.0, 551.0]], corners
  end

  def test_is_as_near_to_a_square_as_the_moments_fit
    shapes = [1, 2, 3, 4, 5, 6, 7, 9, 10, 12, 13, 40].to_h { |count| [count, shape(count)] }

    assert_equal({ 1 => [1, 1], 2 => [2, 1], 3 => [2, 2], 4 => [2, 2], 5 => [3, 2], 6 => [3, 2], 7 => [3, 3], 9 => [3, 3], 10 => [4, 3], 12 => [4, 3], 13 => [4, 4], 40 => [7, 6] }, shapes)
  end

  def test_neighbors_are_as_far_apart_across_as_down = STAGES.each do |stage|
    first, right, below = windows(FILM.with(stage:).sheet(1.0, 2.0, 3.0))

    assert_in_delta right.x - first.x - first.width, below.y - first.y - first.height, 1e-9
    assert_operator right.x - first.x - first.width, :>, 1.0
  end

  def test_every_moment_is_whole_and_on_the_sheet = STAGES.product([1, 2, 3, 7, 12, 40]).each do |stage, count|
    windows(FILM.with(stage:).sheet(*[1.0] * count)).each do |window|
      assert_in_delta stage.width.fdiv(stage.height), window.width / window.height, 1e-9
      assert(inside?(window, stage), "#{count} moments on #{stage.width} by #{stage.height}: #{window}")
    end
  end

  def test_fills_the_sheet_one_way_and_is_in_the_middle_of_it_the_other = STAGES.product([2, 4, 9]).each do |stage, count|
    first, last = windows(FILM.with(stage:).sheet(*[1.0] * count)).minmax_by { [it.y, it.x] }
    margins = [[first.x, stage.width - last.x - last.width], [first.y, stage.height - last.y - last.height]]

    margins.each { |before, after| assert_in_delta before, after, 1e-9 }
    assert_in_delta 0.0, margins.flatten.min, 1e-9
  end

  def test_a_sheet_takes_a_moment = assert_equal "A sheet takes one moment at least", assert_raises(ArgumentError) { FILM.sheet }.message

  private def shape(count) = windows(FILM.sheet(*[1.0] * count)).then { |places| [places.map(&:x).uniq.size, places.map(&:y).uniq.size] }

  private def inside?(window, stage) = window.x > -1e-9 && window.y > -1e-9 && window.x + window.width < stage.width + 1e-9 && window.y + window.height < stage.height + 1e-9

  private def framed(sheet) = sheet.pictures.last.picture.pictures

  # Where each moment is on the sheet.
  private def windows(sheet) = framed(sheet).map { Placed.new(sheet.pictures.last.matrix, it.with(picture: it.picture.look.effects.first.window)).bounds }
end
