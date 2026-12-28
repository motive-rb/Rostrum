# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A Ractor can read a constant only when everything in it is frozen.
class RactorTest < Minitest::Test
  # A ruler whose letters are all 6 pixels wide.
  module Ruler
    def self.width(text, _font) = text.length * 6.0

    def self.metrics(_font) = Rostrum::Metrics.new(ascent: 8.0, descent: 2.0, cap_height: 6.0)
  end

  # Ruby 4.0 warns that Ractor is experimental, and a warning fails the tests.
  def setup
    @experimental = Warning[:experimental]
    Warning[:experimental] = false
  end

  def teardown = Warning[:experimental] = @experimental

  def test_pictures_are_made_and_asked_about_in_any_ractor = assert_equal in_this_ractor, Ractor.new { RactorTest.everything }.value

  private def in_this_ractor = RactorTest.everything

  def self.everything
    picture = arranged(leaves)
    [picture, picture.bounds(ruler: Ruler), arranged(leaves.first(2)).outlines, picture.moved_since(picture, ruler: Ruler), colors, matrices]
  end

  def self.leaves
    font = Rostrum::Font.new(family: "Menlo", size: 10.0)
    [
      Rostrum::Rect.new(0.0, 0.0, 4.0, 4.0),
      Rostrum::Path.new(commands: [[:move, 0.0, 0.0], [:line, 4.0, 4.0], [:close]]),
      Rostrum::Words.new(text: "Cutter", font:, x: 0.0, y: 0.0),
      Rostrum::Image.of(1, 1, "\xFF\x00\x00\xFF".b, x: 0.0, y: 0.0),
    ]
  end

  def self.arranged(pictures)
    look = Rostrum::Look.new(fill: Rostrum::Color::BLACK, effects: [Rostrum::Shadow.new(color: Rostrum::Color::BLACK, blur: 2.0), Rostrum::Clip.new(Rostrum::Rect.new(0.0, 0.0, 8.0, 8.0))])
    Rostrum::Styled.new(look, Rostrum::Placed.new(Rostrum::Matrix.rotation(90) * Rostrum::Matrix.scale(2), Rostrum::Group.new(pictures:)))
  end

  def self.colors
    red = Rostrum::Color.new(255, 0, 0)
    [red.mix(Rostrum::Color::BLACK, 0.5), red.mix(Rostrum::Color::BLACK, 0.5, as: :light), Rostrum::Color.of_light(2.0, 0.9, 0.24), red.light]
  end

  def self.matrices = [Rostrum::Matrix.translation(1, 2).inverse, Rostrum::Matrix.of(Rostrum::Matrix.translation(1, 2))]
end
