# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A Ractor can read a constant only when everything in it is frozen.
class RactorTest < Minitest::Test
  # Ruby 4.0 warns that Ractor is experimental, and a warning fails the tests.
  def setup
    @experimental = Warning[:experimental]
    Warning[:experimental] = false
  end

  def teardown = Warning[:experimental] = @experimental

  def test_the_camera_draws_in_any_ractor = assert_equal 1, Ractor.new { RactorTest.shoot }.value

  # How many frames it shoots of a picture that is filled, lined, and in layers.
  def self.shoot
    red = Rostrum::Color.new(255, 0, 0)
    words = Rostrum::Words.new(text: "Cutter", font: Rostrum::Font.new(family: "Menlo", size: 10.0), x: 2.0, y: 1.0)
    picture = Rostrum::Styled.new(Rostrum::Look.new(stroke: red, opacity: 0.5, blend: :add, effects: [Rostrum::Shadow.new(color: red)]), Rostrum::Group.new(pictures: [Rostrum::Rect.new(0.0, 0.0, 2.0, 2.0), words]))
    frames = []
    Rostrum::CoreGraphics::Camera.new(step: StandInStep.new).shoot(Rostrum::Stage.new(4, 2, red), [picture]) { frames << it }
    frames.size
  end
end
