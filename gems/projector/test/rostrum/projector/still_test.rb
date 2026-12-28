# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The pictures the command writes of a film's moments, with a camera that notes
# what it is asked to shoot.
class StillTest < Minitest::Test
  include Projection

  # A film of 14.5 seconds that shows a rectangle as wide as the time.
  Growing = Data.define do
    def at(time) = Rostrum::Rect.new(0.0, 0.0, time, 1.0)
  end

  # A camera that notes each picture, and gives the same frame of every one.
  class Notes
    attr_reader :pictures

    def initialize(frame) = (@frame = frame) && @pictures = []

    def shoot(_stage, pictures) = pictures.each { (@pictures << it) && yield(@frame) }
  end

  RED = "\xFF\0\0\xFF".b * 8

  def setup
    @score = Score.new
    @camera = Notes.new(Rostrum::Frame.new(4, 2, :png, "a PNG file"))
  end

  def test_writes_the_file_the_camera_gives_and_prints_its_path = in_folder { assert_equal ["out/night-plain-7.25.png\n", "a PNG file"], [run_command("--still", "7.25").first, ::File.binread("out/night-plain-7.25.png")] }

  def test_makes_a_png_of_a_cameras_raw_pixels = in_folder do
    @camera = Notes.new(Rostrum::Frame.new(4, 2, :rgba, RED))
    run_command("--still", "7.25")

    assert_equal Rostrum::Image.of(4, 2, RED, x: 0.0, y: 0.0).png, ::File.binread("out/night-plain-7.25.png")
  end

  def test_shows_the_frame_that_is_on_the_screen = in_folder do
    ["0", "0.016666", "0.016667", "7.25", "7.26", "14.499"].each { run_command("--still", it) }

    assert_equal [0.0, 0.0, 0.016667, 7.25, 7.25, 14.483333], @camera.pictures.map(&:width)
  end

  def test_renders_no_score = in_folder do
    run_command("--still", "7.25")

    assert_equal [0, ["night-plain-7.25.png"]], [@score.calls, Dir.children("out")]
  end

  def test_names_the_time_as_a_person_writes_it = in_folder do
    paths = %w[7 7.0 10 .5 07.250].map { run_command("--still=#{it}").first }

    assert_equal %w[7 7 10 0.5 7.25].map { "out/night-plain-#{it}.png\n" }, paths
  end

  def test_asobis_camera_isnt_in_the_name = in_folder { assert_equal "out/night-7.png\n", capture_io { Rostrum::Projector::Still.new("7").carry_out(booth({ "asobi" => -> { @camera } }), "asobi") }.first }

  def test_the_order_of_the_flags_doesnt_matter = in_folder { assert_equal "clips/night-plain-7.png\n", run_command("--output", "clips", "--still", "7").first }

  def test_a_moment_the_film_doesnt_have_exits_1_before_it_draws = %w[20 14.5 -1].each do |time|
    assert_equal ["", 1, "There's no moment at #{time}: the film is 14.5 seconds long.\n", []], [*run_command("--still", time), @camera.pictures]
  end

  def test_what_isnt_a_number_exits_1_before_it_draws = ["noon", "", "1e1", "7,8"].each do |time|
    assert_equal ["", 1, "#{time.inspect} isn't a time in seconds, such as 7 or 7.25: the film is 14.5 seconds long.\n", []], [*run_command("--still", time), @camera.pictures]
  end

  def test_two_things_to_make_exit_1 = assert_equal ["", 1, "--render and --still each say what to make, so a command has one of them.\n"], run_command("--still", "7", "--render")

  private def film(_camera) = Rostrum::Film.new(seconds: 14.5, stage: STAGE, scene: Growing.new)

  private def booth(cameras) = Rostrum::Projector::Feature.new(name: "night", score: @score, film: method(:film)).booth("out", Rostrum::Projector::Lineup.new(cameras))

  private def run_command(*arguments)
    status = 0
    out, err = capture_io do
      Rostrum::Projector.new(name: "night", score: @score, cameras: { "plain" => -> { @camera } }) { film(it) }.run([*arguments, "--camera", "plain"])
    rescue SystemExit => e
      status = e.status
    end
    [out, status, err]
  end
end
