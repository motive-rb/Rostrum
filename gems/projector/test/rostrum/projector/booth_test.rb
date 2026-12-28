# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

# The files the command writes with --render, with stand-ins for the cameras
# and for ffmpeg.
class BoothTest < Minitest::Test
  include Projection

  def setup = @score = Score.new

  def test_another_camera_writes_the_score_and_a_video_named_for_it = in_folder do |folder|
    out, = capture_io { render("plain") }

    assert_equal [%w[film-plain.mp4 film.wav], "out/film.wav\nout/film-plain.mp4\n"], [Dir.children(File.join(folder, "out")).sort, out]
  end

  def test_asobi_writes_the_score_the_video_and_the_page = in_folder do
    out, = capture_io { render("asobi") }

    assert_equal "out/film.wav\nout/film.mp4\nout/film.html\n", out
  end

  def test_the_page_plays_the_score = in_folder do
    capture_io { render("asobi") }

    assert_includes ::File.read("out/film.html"), "data:audio/wav;base64,"
  end

  def test_the_video_has_the_score_as_its_sound = in_folder do
    capture_io { render("plain") }

    assert_includes JSON.parse(::File.read("out/film-plain.mp4")).fetch("arguments"), "out/film.wav"
  end

  def test_each_render_renders_the_score_once = in_folder do
    capture_io { 2.times { render("asobi") } }

    assert_equal 2, @score.calls
  end

  def test_the_film_is_measured_by_the_camera_that_shoots_it = in_folder do
    handed = []
    feature = Rostrum::Projector.const_get(:Feature).new(name: "film", score: @score, film: -> (camera) { (handed << camera) && film(camera) })
    booth = Rostrum::Projector.const_get(:Booth).new(feature:, output:, lineup: Rostrum::Projector.const_get(:Lineup).new({ "plain" => -> { Camera.new } }))
    capture_io { booth.shoot("plain") }

    assert_instance_of Camera, handed.first
  end

  private def render(name)
    cameras = { "asobi" => -> { Camera.new }, "plain" => -> { Camera.new } }
    feature = Rostrum::Projector.const_get(:Feature).new(name: "film", score: @score, film: method(:film))
    order = Rostrum::Projector.const_get(:Order).parse(["--render", "--camera", name], cameras.keys)
    order.job.carry_out(Rostrum::Projector.const_get(:Booth).new(feature:, output:, lineup: Rostrum::Projector.const_get(:Lineup).new(cameras)), order.shooter)
  end

  private def output = Rostrum::Projector.const_get(:Output).new(names: Rostrum::Projector.const_get(:Names).new(folder: "out", name: "film"), ffmpeg: FFMPEG)
end
