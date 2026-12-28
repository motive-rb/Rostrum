# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

# The files the command writes of a stretch of a film, with stand-ins for the
# cameras and for ffmpeg.
class CutTest < Minitest::Test
  include Projection

  # A score of 14.5 seconds, at ten samples a second of a byte each, that counts.
  class Counting < Score
    def call = super && Projection::Wave.new(["RIFF", 181, "WAVE", "fmt ", 16, 1, 1, 10, 10, 1, 8, "data", 145, *0...145].pack("a4Va4a4VvvVVvva4VC145"))
  end

  def setup = @score = Counting.new

  def test_writes_the_video_and_the_score_of_the_stretch = in_folder do
    out, = cut("--from", "12", "--to", "14.5")

    assert_equal ["out/night-12-14.5.wav\nout/night-plain-12-14.5.mp4\n", 150, (120...145).to_a], [out, frames("night-plain-12-14.5"), samples("night-12-14.5")]
  end

  def test_the_video_has_the_stretchs_score_as_its_sound = in_folder do
    cut("--from", "12")

    assert_includes video("night-plain-12-14.5").fetch("arguments"), "out/night-12-14.5.wav"
  end

  def test_asobis_stretch_comes_without_the_page = in_folder { assert_equal "out/night-12-14.5.wav\nout/night-12-14.5.mp4\n", cut("--from", "12", camera: "asobi").first }

  def test_starts_at_the_films_start_unless_told = in_folder do
    cut("--to", "0.5")

    assert_equal [30, (0...5).to_a], [frames("night-plain-0-0.5"), samples("night-0-0.5")]
  end

  def test_each_frame_is_one_the_whole_film_has = in_folder do
    times = []
    capture_io { Rostrum::Projector.const_get(:Cut).new(from: "12.01", to: "12.06").carry_out(booth(times), "plain") }

    assert_equal [12.0, 12.016667, 12.033333, 12.05], times
  end

  def test_what_the_film_doesnt_have_exits_1_before_the_score_is_rendered = on_path do
    {
    %w[--from 14.5] => "There's no moment at 14.5: the film is 14.5 seconds long.",
    %w[--to 14.6] => "There's no moment at 14.6: the film is 14.5 seconds long.",
    %w[--to noon] => "\"noon\" isn't a time in seconds, such as 7 or 7.25: the film is 14.5 seconds long.",
    %w[--from 14 --to 12] => "There's nothing from 14 to 12: --from has to be before --to, and the film is 14.5 seconds long.",
    %w[--from 12 --to 12] => "There's nothing from 12 to 12: --from has to be before --to, and the film is 14.5 seconds long.",
    }.each { |flags, message| assert_equal [message, 0], [refusal("--render", *flags), @score.calls] }
  end

  def test_from_and_to_go_with_render = [%w[--from 12], %w[--to 12], %w[--still 7 --to 12]].each do |flags|
    assert_equal "--from and --to keep --render to a stretch of the film, so they go with --render.", refusal(*flags)
  end

  private def cut(*flags, camera: "plain")
    order = Rostrum::Projector.const_get(:Order).parse(["--render", *flags, "--camera", camera], %w[asobi plain])
    capture_io { order.job.carry_out(booth, order.shooter) }
  end

  private def refusal(*flags)
    _, err = capture_io { assert_raises(SystemExit) { Rostrum::Projector.new(name: "night", score: @score, cameras: { "plain" => -> { Camera.new } }) { film([]) }.run([*flags, "--camera", "plain"]) } }
    err.chomp
  end

  # A film of 14.5 seconds, which adds each time it is asked about to +times+.
  private def film(times)
    scene = Object.new
    scene.define_singleton_method(:at) { |time| (times << time) && Rostrum::Rect.new(0.0, 0.0, 1.0, 1.0) }
    Rostrum::Film.new(seconds: 14.5, stage: STAGE, scene:)
  end

  private def booth(times = [])
    feature = Rostrum::Projector.const_get(:Feature).new(name: "night", score: @score, film: -> (_) { film(times) })
    Rostrum::Projector.const_get(:Booth).new(feature:, output: Rostrum::Projector.const_get(:Output).new(names: Rostrum::Projector.const_get(:Names).new(folder: "out", name: "night"), ffmpeg: FFMPEG), lineup: Rostrum::Projector.const_get(:Lineup).new({ "asobi" => -> { Camera.new }, "plain" => -> { Camera.new } }))
  end

  private def video(name) = JSON.parse(::File.read("out/#{name}.mp4"))

  # STAGE has 4 by 2 pixels, of 4 bytes each.
  private def frames(name) = video(name).fetch("bytes") / 32

  private def samples(name) = ::File.binread("out/#{name}.wav").unpack("x40V").then { |size,| ::File.binread("out/#{name}.wav").byteslice(44, size).bytes }
end
