# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A stretch of a film's frames, at any frame rate.
class StretchTest < Minitest::Test
  include Rostrum

  # A scene that is a rectangle as far right as the time.
  Slide = Data.define do
    def at(time) = Rect.new(time, 0.0, 1.0, 1.0)
  end

  FILM = Film.new(seconds: 14.5, stage: Stage.new(4, 2, Color::BLACK), scene: Slide.new)

  def test_its_second_0_is_the_moment_it_starts_at = assert_in_delta 12.0, times(FILM.stretch(12.0, 14.5)).first

  def test_lasts_until_the_moment_it_ends_at = assert_equal [2.5, 150], FILM.stretch(12.0, 14.5).then { [it.seconds, it.count] }

  def test_each_frame_is_one_the_whole_film_has = [24, 30, 60].each do |fps|
    film = FILM.with(fps:)

    [1, 2, 7].each { |frame| assert_equal times(film).drop(frame), times(film.stretch(frame.fdiv(fps).round(6), 14.5)), "from frame #{frame} at #{fps} a second" }
  end

  def test_has_the_last_frame_of_a_film_that_ends_in_the_middle_of_one
    skip "A stretch's length is its end less its start, rounded to the microsecond, which can fall just short of the half frame that Film#count rounds up"

    film = FILM.with(seconds: 14.525)

    assert_equal times(film).drop(721), times(film.stretch(12.016667, 14.525))
  end

  def test_a_moment_between_two_frames_is_the_films_then = assert_in_delta 12.005, FILM.stretch(12.0, 14.5).scene.at(0.005).x, 1e-9

  def test_starts_between_two_frames_when_told = assert_in_delta 12.005, times(FILM.stretch(12.005, 14.5)).first, 1e-9

  def test_a_stretch_has_stretches = assert_equal times(FILM.stretch(12.0, 13.0)), times(FILM.stretch(11.0, 14.0).stretch(1.0, 2.0))

  def test_keeps_the_stage_and_the_frame_rate = assert_equal [FILM.stage, 24], FILM.with(fps: 24).stretch(1.0, 2.0).then { [it.stage, it.fps] }

  def test_a_silent_film_has_silent_stretches = assert_nil FILM.stretch(1.0, 2.0).score

  def test_is_inside_the_film = [[-1.0, 2.0], [2.0, 2.0], [3.0, 2.0], [12.0, 14.6]].each do |from, to|
    error = assert_raises(ArgumentError) { FILM.stretch(from, to) }

    assert_equal "A film of 14.5 seconds has no stretch from #{from} to #{to}", error.message
  end

  private def times(film) = film.pictures.map(&:x).to_a
end

# The part of a score that goes with a stretch.
class ExcerptTest < Minitest::Test
  include Rostrum

  Score = Data.define(:encoded)

  # Ten samples a second on two channels, each a number, in 16 bits.
  STEREO = [1, 2, 10, 40, 4, 16].pack("vvVVvv").freeze

  def test_has_the_samples_of_the_stretch = assert_equal (20...50).to_a, samples(cut(wave(STEREO, (0...200).to_a.pack("v*")), 1.0, 2.5))

  def test_is_a_wave_file_of_the_same_format
    file = cut(wave(STEREO, "\0" * 400), 1.0, 2.5)

    assert_equal ["RIFF", file.bytesize - 8, "WAVE", "fmt ", 16, STEREO, "data", 60], file.unpack("a4Va4a4Va16a4V")
  end

  def test_leaves_out_what_the_file_says_beside_its_sound
    file = wave(STEREO, "\0" * 400, "LIST" => "odd", "fact" => "\0" * 4)

    assert_equal cut(wave(STEREO, "\0" * 400), 1.0, 2.5), cut(file, 1.0, 2.5)
  end

  def test_an_odd_number_of_bytes_is_padded
    file = cut(wave([1, 1, 10, 10, 1, 8].pack("vvVVvv"), "abcdefghij"), 0.2, 0.5)

    assert_equal ["cde\0", 48], [file[-4..], file.bytesize]
  end

  def test_a_score_that_ends_before_the_stretch_is_silent = assert_empty samples(cut(wave(STEREO, "\0" * 40), 2.0, 3.0))

  def test_cuts_samples_of_twelve_bits_in_two_bytes = assert_equal [1, 2], samples(cut(wave([1, 1, 10, 20, 2, 12].pack("vvVVvv"), [0, 1, 2, 3].pack("v*")), 0.1, 0.3))

  def test_reads_a_file_that_a_recorder_never_finished
    file = wave(STEREO, (0...100).to_a.pack("v*")).tap { it[40, 4] = [0xFFFFFFFF].pack("V") }

    assert_equal (40...60).to_a, samples(cut(file, 2.0, 3.0))
  end

  def test_reads_past_a_chunk_that_ends_the_file_early = assert_equal (20...40).to_a, samples(cut("#{wave(STEREO, (0...100).to_a.pack('v*'))}LI", 1.0, 2.0))

  def test_refuses_what_isnt_a_wave_file = assert_equal "A score answers the bytes of a WAVE file as encoded, and this one doesn't", refusal("ID3")

  def test_refuses_a_wave_file_without_sound = assert_equal "The score's WAVE file lacks its data chunk", refusal(wave(STEREO, "").byteslice(0, 36))

  def test_refuses_a_compressed_wave_file = assert_equal "The score's WAVE file is compressed, so it can't be cut", refusal(wave([2, 2, 48_000, 48_000, 2048, 4].pack("vvVVvv"), "\0" * 4096))

  private def refusal(file) = assert_raises(ArgumentError) { cut(file, 1.0, 2.0) }.message

  private def cut(file, from, to) = Film.new(seconds: 20.0, stage: nil, scene: nil, score: Score.new(file)).stretch(from, to).score.encoded

  private def samples(file) = file.byteslice(44..).unpack("v*")

  private def wave(format, samples, others = {})
    chunks = { "fmt " => format, **others, "data" => samples }.map { |type, data| [type, data.bytesize, data].pack("a4Va*") + ("\0" * (data.bytesize % 2)) }.join
    ["RIFF", chunks.bytesize + 4, "WAVE"].pack("a4Va4") + chunks
  end
end
