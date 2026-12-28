# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The command, as a film's executable runs it. Writing a video needs ffmpeg,
# so these tests give the projector a camera that shoots no frame, which
# fails the print before ffmpeg would start; BoothTest writes videos.
class ProjectorTest < Minitest::Test
  include Projection

  def setup = @score = Score.new

  def teardown = ::Asobi::Sketch.forget

  def test_help_prints_the_flags_and_exits_0_whatever_else_is_given
    out, status = command("--render", "--nonsense", "-h")

    assert_equal [0, true], [status, out.include?("--camera NAME")]
  end

  def test_help_names_every_camera = assert_includes command("--help", cameras: { "plain" => -> { Camera.new } }).first, "asobi, core_graphics, plain"

  def test_an_unknown_flag_exits_1_and_lists_the_flags
    _, status, err = command("--nonsense")

    assert_equal [1, true, true], [status, err.start_with?("invalid option: --nonsense"), err.include?("--output DIR")]
  end

  def test_an_unknown_argument_exits_1 = assert_equal [1, "film.rb isn't an argument the command takes"], command("film.rb").drop(1).then { [it[0], it[1].lines.first.chomp] }

  def test_an_unknown_camera_exits_1_and_lists_the_cameras = assert_equal [1, "There's no camera named metal. The cameras are asobi, core_graphics.\n"], command("--render", "--camera", "metal").drop(1)

  def test_a_camera_without_render_exits_1 = assert_equal [1, "--camera chooses the camera for --render, --still, or --sheet, so it goes with one of them.\n"], command("--camera", "core_graphics").drop(1)

  def test_a_camera_whose_library_wont_load_exits_1_with_the_reason
    broken = { "metal" => -> { raise LoadError, "cannot load such file -- metal" } }

    on_path { assert_equal [1, "The metal camera won't load: cannot load such file -- metal\n"], command("--render", "--camera", "metal", cameras: broken).drop(1) }
  end

  def test_a_film_cant_add_a_camera_by_a_name_the_projector_has
    error = assert_raises(ArgumentError) { Rostrum::Projector.new(name: "film", score: @score, cameras: { "asobi" => -> { Camera.new } }) { film(it) } }

    assert_equal "The projector already has a camera named asobi", error.message
  end

  def test_the_live_view_shows_the_film_measured_by_asobis_camera_with_its_score = in_folder do
    handed = nil
    out, = live { |camera| handed = camera }

    assert_equal [Rostrum::Asobi::Camera, "out/film.wav\n", true], [handed.class, out, ::Asobi::Sketch.reel.dig("song", "film")]
  end

  def test_the_live_view_writes_the_score_only_when_its_missing = in_folder do
    2.times { live }

    assert_equal [1, ::File.binread("out/film.wav")], [@score.calls, EMPTY_WAVE]
  end

  # What asobi's player can't show, and why: it shows a minute at most, at 60
  # frames a second.
  UNSHOWABLE = {
    { seconds: 61.0 } => "asobi's player keeps 3600 frames, and the film has 3660",
    { fps: 24 } => "asobi's player shows 60 frames a second, not 24",
  }.freeze

  def test_a_film_that_the_live_view_cant_show_exits_1_with_the_reason = UNSHOWABLE.each do |film, reason|
    in_folder { assert_equal [["", 1, "asobi can't show this film, live or on a page: #{reason}.\n"], []], [refused_live(film), Dir.children(".")] }
  end

  def test_the_live_view_writes_to_the_output_folder = in_folder { assert_equal "clips/film.wav\n", live("--output", "clips").first }

  def test_render_writes_the_score_and_hands_the_video_to_ffmpeg = in_folder do
    empty = Camera.new(empty: true)
    error = on_path { assert_raises(ArgumentError) { projector.render(empty, as: "lota") } }

    assert_equal ["no frame came for ffmpeg to write", 1, true], [error.message, @score.calls, ::File.exist?("out/film.wav")]
  end

  def test_render_writes_to_the_folder_its_given = in_folder do
    on_path { assert_raises(ArgumentError) { projector.render(Camera.new(empty: true), as: "lota", output: "clips") } }

    assert_path_exists "clips/film.wav"
  end

  def test_the_render_flag_shoots_with_the_camera_named = in_folder do
    cameras = { "plain" => -> { Camera.new(empty: true) } }

    on_path { assert_raises(ArgumentError) { capture_io { projector(cameras).run(%w[--render --camera plain]) } } }
  end

  def test_choosing_core_graphics_loads_step_and_the_camera = assert_equal "Rostrum::CoreGraphics::Camera", Rostrum::Projector.const_get(:Cameras).new({}).lineup(nil).camera("core_graphics").class.name

  def test_the_gem_loads_neither_core_graphics_nor_step
    loaded = IO.popen([Gem.ruby, "-e", 'require "rostrum/projector"; print [defined?(Rostrum::CoreGraphics), defined?(Step)].inspect'], &:read)

    assert_equal "[nil, nil]", loaded
  end

  def test_render_without_ffmpeg_exits_1_with_what_to_install = in_folder do
    message = "Writing a video takes ffmpeg, and there's no ffmpeg on the PATH. Install it from https://ffmpeg.org, or add its folder to the PATH.\n"

    made = 0
    cameras = { "plain" => -> { (made += 1) && Camera.new } }
    on_path({}) do
      [%w[--render --camera plain], %w[--render], %w[--render --from 0 --camera plain]].each { assert_equal [1, message], command(*it, cameras:).drop(1) }
    end

    assert_equal [0, 0, []], [made, @score.calls, Dir.children(".")]
  end

  def test_render_from_ruby_raises_without_ffmpeg_before_the_score_is_rendered = in_folder do
    error = on_path({}) { assert_raises(IOError) { projector.render(Camera.new, as: "lota") } }

    assert_equal [true, 0, []], [error.message.start_with?("Writing a video takes ffmpeg"), @score.calls, Dir.children(".")]
  end

  def test_a_still_and_a_sheet_need_no_ffmpeg = in_folder do
    cameras = { "plain" => -> { Camera.new } }
    on_path({}) { capture_io { [%w[--still 0], %w[--sheet 0,0.02]].each { projector(cameras).run([*it, "--camera", "plain"]) } } }

    assert_equal %w[film-plain-0-0.02.png film-plain-0.png], Dir.children("out").sort
  end

  private def projector(cameras = {}) = Rostrum::Projector.new(name: "film", score: @score, cameras:) { film(it) }

  private def command(*arguments, cameras: {})
    status = 0
    out, err = capture_io do
      projector(cameras).run(arguments)
    rescue SystemExit => e
      status = e.status
    end
    [out, status, err]
  end

  # The film that a sketch runs, since a sketch reaches no variable of a test's.
  class << self
    attr_accessor :film
  end

  # The live view runs a film's code again at each save, and shows on the page
  # what the code raised.
  def test_the_live_view_says_why_it_cant_show_a_film_that_was_saved
    self.class.film = Rostrum::Projector.new(name: "film", score: @score) { film(Camera.new).with(fps: 24) }

    assert_includes ::Asobi::Sketch.run("ProjectorTest.film.run(%w[--chrome chrome])").fetch("error"), UNSHOWABLE.fetch({ fps: 24 })
  end

  private def refused_live(changes)
    status = 0
    out, err = capture_io do
      Rostrum::Projector.new(name: "film", score: @score) { film(Camera.new).with(**changes) }.run(["--chrome", "chrome"])
    rescue SystemExit => e
      status = e.status
    end
    [out, status, err]
  end

  private def live(*arguments)
    ENV["ASOBI_LIVE"], before = "0", ENV.fetch("ASOBI_LIVE", nil)
    chrome = File.join(Dir.pwd, "chrome")
    capture_io { Rostrum::Projector.new(name: "film", score: @score) { |camera| yield camera if block_given?; film(Camera.new) }.run([*arguments, "--chrome", chrome]) }
  ensure
    ENV["ASOBI_LIVE"] = before
  end
end
