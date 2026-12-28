# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

class CameraTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(4, 2, Color.new(18, 16, 13))
  CHROME = File.expand_path("../../stand_in/chrome.rb", __dir__)

  def test_each_picture_comes_back_as_a_png_frame_of_the_stage = in_folder do |folder|
    frames = shoot(folder, 3)

    assert_equal [[4, 2, :png, "PNG 1"], [4, 2, :png, "PNG 2"], [4, 2, :png, "PNG 3"]], frames.map { it.to_h.values }
  end

  def test_chrome_runs_headless_over_a_pipe_in_srgb = in_folder do |folder|
    shoot(folder, 1)
    switches = notes(folder).first

    assert_equal [*Rostrum::Asobi.const_get(:Chrome)::SWITCHES, "about:blank"], switches.reject { it.start_with?("--user-data-dir=", "--remote-debugging-io-pipes=") }
  end

  def test_a_tab_of_the_stages_size_loads_one_page_and_draws_picture_by_picture = in_folder do |folder|
    shoot(folder, 2)
    methods = notes(folder).drop(1).map { it.fetch("method") }

    assert_equal %w[Target.createTarget Target.attachToTarget Emulation.setDeviceMetricsOverride Page.enable Page.navigate] + (%w[Runtime.evaluate Page.captureScreenshot] * 2), methods
  end

  def test_each_picture_is_drawn_from_a_reel_of_its_own = in_folder do |folder|
    shoot(folder, 2)
    reels = notes(folder).drop(1).filter_map { it.dig("params", "expression") }.map { JSON.parse(it[/\Adraw\((.*)\)\z/m, 1]) }

    assert_equal [["move", -1.5, -0.5], ["move", -0.5, -0.5]], reels.map { it.fetch("scene").first(3) }
  end

  def test_a_picture_is_shot_before_the_next_is_worked_out = in_folder do |folder|
    asked = []
    pictures = (0..).lazy.map { |across| Rect.new((asked << across).last.to_f, 0.0, 1.0, 1.0) }
    camera(folder).enum_for(:shoot, STAGE, pictures).first(2)

    assert_equal [0, 1], asked
  end

  def test_a_picture_that_asobi_refuses_is_named_by_its_frame = in_folder do |folder|
    pictures = [Rect.new(0.0, 0.0, 1.0, 1.0), Words.new(text: "a" * 10_001, font: Font.new(family: "Menlo", size: 1.0), x: 0.0, y: 0.0)]
    error = assert_raises(ArgumentError) { camera(folder).shoot(STAGE, pictures) { nil } }

    assert_match(/\AFrame 1, counting from 0, can't be drawn: .*10,000 characters/, error.message)
  end

  def test_what_the_page_refuses_is_named_by_its_frame = in_folder do |folder|
    error = assert_raises(ArgumentError) { camera(folder, "throws.log").shoot(STAGE, [Rect.new(0.0, 0.0, 1.0, 1.0)]) { nil } }

    assert_equal "Frame 0, counting from 0, can't be drawn: EncodingError: The source image cannot be decoded.", error.message
  end

  def test_an_image_that_chrome_cant_read_is_named_by_its_place_and_frame = in_folder do |folder|
    photo = Image.new(png: "unreadable", x: 1.0, y: 0.5, width: 2.0, height: 1.0)
    error = assert_raises(ArgumentError) { camera(folder).shoot(STAGE, [Rect.new(0.0, 0.0, 1.0, 1.0), photo]) { nil } }

    assert_equal "Frame 1, counting from 0, can't be drawn: Chrome can't read the image at 1.0, 0.5, 2.0 wide and 1.0 tall", error.message
  end

  def test_an_error_of_whoever_takes_the_frames_is_left_alone = in_folder do |folder|
    error = assert_raises(ArgumentError) { camera(folder).shoot(STAGE, [Rect.new(0.0, 0.0, 1.0, 1.0)]) { raise ArgumentError, "no room" } }

    assert_equal "no room", error.message
  end

  def test_a_chrome_that_stops_answering_fails_the_shot = in_folder do |folder|
    assert_raises(IOError) { camera(folder, "broken.log").shoot(STAGE, [Rect.new(0.0, 0.0, 1.0, 1.0)]) { nil } }
  end

  private def camera(folder, log = "chrome.log") = Rostrum::Asobi::Camera.new(chrome: [Gem.ruby, CHROME, File.join(folder, log)])

  private def shoot(folder, count) = [].tap { |frames| camera(folder).shoot(STAGE, Array.new(count) { Rect.new(it.to_f, 0.0, 1.0, 1.0) }) { frames << it } }

  private def notes(folder) = File.readlines(File.join(folder, "chrome.log")).map { JSON.parse(it) }.reject { it == "exited" }

  private def in_folder(&) = Dir.mktmpdir("rostrum-asobi-", &)
end

class PaperTest < Minitest::Test
  include Rostrum

  PAPER = Rostrum::Asobi.const_get(:Paper).new(Stage.new(1920, 1080, Color.new(18, 16, 13)))

  def test_the_paper_is_the_stage_in_its_color = assert_equal [[-960, -540, 1920, 1080], [18, 16, 13, 1]], reel(Rect.new(0.0, 0.0, 10.0, 10.0)).values_at("view", "background")

  def test_a_picture_that_draws_nothing_leaves_the_stage = assert_equal [[18, 16, 13, 1], ["group", []]], reel(Group.new(pictures: [])).values_at("background", "scene")

  private def reel(picture) = PAPER.reel(Rostrum::Asobi::Writer.art(picture))
end
