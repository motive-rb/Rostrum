# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tempfile"
require "test_helper"

# A Ractor can read a constant only when everything in it is frozen.
class RactorTest < Minitest::Test
  FONT_FILE = Tempfile.create(["rostrum-lota-", ".ttf"]).tap { it.write("font") and it.close }.path.freeze
  Minitest.after_run { File.delete(FONT_FILE) }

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
    path = Rostrum::Path.new(commands: [[:move, 0.0, 0.0], [:cubic, 1.0, 0.0, 2.0, 1.0, 2.0, 2.0], [:close]])
    look = Rostrum::Look.new(stroke: red, opacity: 0.5, blend: :add, effects: [Rostrum::Shadow.new(color: red, blur: 2.0), Rostrum::Clip.new(path)])
    frames = []
    camera = Rostrum::Lota::Camera.new(lota: StandInLota.new, fonts: { "Menlo" => FONT_FILE })
    camera.shoot(Rostrum::Stage.new(4, 2, red), [Rostrum::Styled.new(look, Rostrum::Group.new(pictures: [path, words]))]) { frames << it }
    frames.size
  end
end
