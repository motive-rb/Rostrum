# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"
require "test_helper"

class ScreeningTest < Minitest::Test
  include Rostrum

  Wipe = Data.define(:width) do
    def at(time) = Rect.new(0.0, 0.0, width * time, 2.0)
  end

  STAGE = Stage.new(4, 2, Color.new(18, 16, 13))
  FILM = Film.new(seconds: 0.05, stage: STAGE, scene: Wipe.new(80.0))

  def setup = @folder = Dir.mktmpdir("rostrum-asobi-")

  def teardown
    ::Asobi::Sketch.forget
    FileUtils.rm_rf(@folder)
  end

  def test_a_saved_page_plays_the_film_once_from_a_click = assert_equal ["react", { "turn" => "click" }], saved.fetch("scene").first(2)

  def test_a_click_anywhere_on_the_stage_starts_the_film = assert_equal [-2, -1, 4, 2], saved.fetch("scene").dig(2, 4)

  def test_a_saved_page_holds_a_frame_for_each_of_the_films = assert_equal FILM.count, saved.dig("frames", 0, "n")

  def test_a_saved_page_is_the_stage_in_its_color = assert_equal [[-2, -1, 4, 2], [18, 16, 13, 1]], saved.values_at("view", "background")

  def test_a_saved_page_plays_the_score_as_a_films = assert_equal [true, "data:audio/wav;base64,"], saved(score: wave).fetch("song").then { [it["film"], it["src"][0, 22]] }

  def test_a_page_without_a_score_has_no_song = refute saved.key?("song")

  def test_a_song_that_is_no_films_score_is_as_asobi_plays_it = assert_equal %w[id src], ::Asobi::Song.open(wave("song.wav")).entry.keys

  def test_the_live_view_shows_the_film_once_from_a_click_with_its_score
    live { Rostrum::Asobi::Screening.new(film: FILM, score: wave).show }
    reel = ::Asobi::Sketch.reel

    assert_equal [["react", { "turn" => "click" }], true], [reel.fetch("scene").first(2), reel.dig("song", "film")]
  end

  def test_the_live_view_of_a_film_without_a_score_plays_no_song
    live { Rostrum::Asobi::Screening.new(film: FILM).show }

    assert_nil ::Asobi::Sketch.song
  end

  def test_a_film_longer_than_the_player_keeps_is_refused
    long = FILM.with(seconds: (Rostrum::Asobi.const_get(:Page)::MINUTE + 1).fdiv(FILM.fps))
    assert_raises(ArgumentError) { Rostrum::Asobi::Screening.new(film: long) }
  end

  def test_only_a_film_at_the_players_frames_a_second_is_shown = assert_raises(ArgumentError) { Rostrum::Asobi::Screening.new(film: FILM.with(fps: 30)) }

  Grain = Data.define(:pngs) do
    def at(time) = Image.new(png: pngs[(time * 60).round % pngs.size], x: 1.0, y: 0.5, width: 2.0, height: 1.0)
  end

  def test_images_that_a_page_has_no_room_for_are_named_by_place_and_frame
    pngs = Array.new(3) { Dots.png(it) + ("\0" * 6_000_000) }
    error = assert_raises(Rostrum::Asobi::Undrawable) { saved(film: FILM.with(scene: Grain.new(pngs))) }

    room = "a page of asobi's player holds 15.0 MB of a film's images, and the image at 1.0, 0.5, 2.0 wide and 1.0 tall makes them 18.0 MB"

    assert_equal "Frame 2, counting from 0, can't be drawn: #{room}. #{Rostrum::Asobi.const_get(:Inset)::ADVICE}", error.message
  end

  def test_an_image_that_every_frame_has_counts_once = assert_equal 1, saved(film: FILM.with(scene: Grain.new([Dots.png(1) + ("\0" * 6_000_000)]))).fetch("images").size

  def test_an_image_of_more_than_ten_megabytes_is_shown
    large = saved(film: FILM.with(scene: Grain.new([Dots.png(1) + ("\0" * 11_000_000)])))
    script = "#{::Asobi::Reel.inline_js(::Asobi::Reel::PAINTER.first)}\nmodule.exports.reel(JSON.parse(require('fs').readFileSync(0, 'utf8'))); console.log('ok')"

    assert_equal "ok\n", Open3.capture2("node", "-e", script, stdin_data: JSON.generate(large)).first
  end

  def test_the_live_view_of_a_player_that_the_gem_doesnt_know_is_refused_at_once
    Rostrum::Asobi.const_get(:Edits).add("flat.js", { "a passage that asobi took out" => "" })

    assert_raises(Rostrum::Asobi::Moved) { live { Rostrum::Asobi::Screening.new(film: FILM, score: wave).show } }
    assert_nil ::Asobi::Sketch.song
  ensure
    Rostrum::Asobi.const_get(:Edits).const_get(:LIST).delete("flat.js")
  end

  # An empty mono WAVE file at 48 kHz, which asobi plays as a song.
  EMPTY_WAVE = ["RIFF", 36, "WAVE", "fmt ", 16, 1, 1, 48_000, 96_000, 2, 16, "data", 0].pack("a4Va4a4VvvVVvva4V")

  private def wave(name = "score.wav") = File.join(@folder, name).tap { File.binwrite(it, EMPTY_WAVE) }

  private def saved(film: FILM, score: nil)
    path = File.join(@folder, "film.html")
    Rostrum::Asobi::Screening.new(film:, score:).save(path)
    JSON.parse(File.read(path)[/\.update\((\{.*\})\);$/, 1])
  end

  private def live
    ENV["ASOBI_LIVE"], before = "0", ENV.fetch("ASOBI_LIVE", nil)
    yield
  ensure
    ENV["ASOBI_LIVE"] = before
  end
end
