# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# How words move in a real Chrome, pixel by pixel, under a picture that slides or
# zooms a little in each frame. The gate doesn't run this. Run it with
# `mise x -- bundle exec ruby gems/asobi/test/in_chrome/words.rb`.
require "minitest/autorun"
require "rostrum/asobi"

class WordsInChromeTest < Minitest::Test
  include Rostrum

  BLACK = Color.new(red: 0, green: 0, blue: 0)
  WHITE = Look.new(fill: Color.new(red: 255, green: 255, blue: 255))
  STAGE = Stage.new(120, 120, BLACK)
  FONT = Font.new(family: ENV.fetch("FAMILY", "Menlo"), size: 20.0)
  CHROME = ENV.fetch("CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")

  def camera = @camera ||= Rostrum::Asobi::Camera.new(chrome: [CHROME])

  def test_words_slide_as_smoothly_as_a_rectangle = assert_smooth((0..20).map { Matrix.translation(0.0, it / 10.0) })

  def test_words_zoom_as_smoothly_as_a_rectangle = assert_smooth((0..40).map { Matrix.scale(1.0 + (it / 40.0)) })

  # An H and a rectangle both stand on 30, so their feet keep together.
  private def assert_smooth(matrices)
    apart = feet(Words.new(text: "H", font: FONT, x: 30.0, y: camera.metrics(FONT).middle(30.0)), matrices).zip(feet(Rect.new(25.0, 15.0, 10.0, 15.0), matrices)).map { |words, box| words - box }
    assert_operator apart.each_cons(2).map { |one, two| (two - one).abs }.max, :<, 0.25
  end

  # How far down the picture's foot is in each frame, to a fraction of a pixel.
  private def feet(picture, matrices)
    pictures = matrices.map { Styled.new(WHITE, Placed.new(it, picture)) }
    frames = []
    camera.shoot(STAGE, pictures) { frames << it }
    frames.map { |frame| foot(gray(frame)) }
  end

  # The column with the most ink is one that the letter's stem fills.
  private def foot(rows)
    column = rows.transpose.max_by(&:sum)
    last = column.rindex { it > 0.98 } || column.each_index.max_by { column[it] }
    last + 1 + column[(last + 1)..].sum
  end

  private def gray(frame)
    bytes = IO.popen(["ffmpeg", "-v", "error", "-i", "-", "-f", "rawvideo", "-pix_fmt", "gray", "-"], "r+b") do |pipe|
      pipe.write(frame.bytes)
      pipe.close_write
      pipe.read
    end
    bytes.bytes.map { it / 255.0 }.each_slice(STAGE.width).to_a
  end
end
