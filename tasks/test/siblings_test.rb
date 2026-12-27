# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"
require "foley"
require "fount"
require "rostrum"
require "tmpdir"

# Fount casts the font files of its tests from a description, and so does the
# test here, from the checkout that Bundler installed.
require File.join(Gem.loaded_specs.fetch("fount").full_gem_path, "test", "foundry")

# DopeSheet makes a film's motion, Foley its score, and Fount the outlines of
# its words, and none of them names a type of Rostrum's, nor Rostrum one of
# theirs. So these tests put their values in a film, at the commits that
# Gemfile.lock locks.
class SiblingsTest < Minitest::Test
  parallelize_me!

  STAGE = Rostrum::Stage.new(width: 4, height: 2, background: Rostrum::Color::BLACK)
  FFMPEG = [Gem.ruby, File.expand_path("../../gems/rostrum/test/stand_in/ffmpeg.rb", __dir__)].freeze

  RISE = DopeSheet::Tween.new(from: 0.0, to: 10.0, duration: 1.0)

  # Each kind of part, with where it is in the two frames of a second at 2 frames a second.
  PARTS = {
    "track" => [DopeSheet::Track.new.key(0.0, x: 0.0).key(1.0, x: 10.0), [{ x: 0.0 }, { x: 5.0 }]],
    "tween" => [RISE, [0.0, 5.0]],
    "dial" => [DopeSheet::Dial.steady(2.0), [2.0, 2.0]],
    "fade" => [DopeSheet::Fade.new(start: 0.5), [0.0, 1.0]],
    "timeline" => [DopeSheet::Timeline.of(first: 0.5, second: 0.5), [[:first, 0.0], [:second, 0.0]]],
    "sheet" => [DopeSheet::Sheet.new.put(:x, RISE), [{ x: 0.0 }, { x: 5.0 }]],
  }.freeze

  # A scene that shows where a timeline is: a rectangle further right after the cut.
  Shots = Data.define(:timeline) do
    def at(time) = Rostrum::Rect.new((timeline.at(time).first == :opening) ? 0 : 1, 0, 1, 1)
  end

  # A camera that gives a blank frame of each picture.
  Blank = Data.define do
    def shoot(stage, pictures) = pictures.each { yield stage.frame(:rgba, "\0".b * 32) }
  end

  PARTS.each do |kind, (part, places)|
    define_method(:"test_a_dope_sheet_#{kind}_is_a_scene") { assert_equal places, Rostrum::Film.new(seconds: 1.0, stage: STAGE, scene: part, fps: 2).pictures.to_a }
  end

  def test_a_dope_sheet_cut_lands_on_its_frame
    film = Rostrum::Film.new(seconds: 1.0, stage: STAGE, scene: Shots.new(DopeSheet::Timeline.of(opening: 0.5, ending: 0.5)))

    assert_equal 30, film.pictures.map(&:x).to_a.index(1.0)
  end

  def test_a_fount_path_is_a_path = Dir.mktmpdir("rostrum-font-") do |folder|
    file = File.join(folder, "proof.ttf")
    File.binwrite(file, Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of([[100, 0], [300, 0], [300, 200]]) }).cast)
    word = Fount::FontFile.new(file).faces.first.at(100).path("A")

    assert_equal [[:move, 10.0, 0.0], [:line, 30.0, 0.0], [:line, 30.0, -20.0], [:close]], Rostrum::Path.of(word).commands
  end

  def test_a_foley_wave_is_a_score = Dir.mktmpdir("rostrum-score-") do |folder|
    wave = Foley::Wave.new([Foley::Clip.new([0.0, 0.5, -0.5])], rate: 8000)
    film = Rostrum::Film.new(seconds: 0.05, stage: STAGE, scene: Shots.new(DopeSheet::Timeline.of(opening: 1.0)), score: wave)
    Rostrum::Print.new(path: File.join(folder, "film.mp4"), ffmpeg: FFMPEG).make(film, Blank.new)

    assert_equal wave.encoded, File.binread(File.join(folder, "film.wav"))
  end
end
