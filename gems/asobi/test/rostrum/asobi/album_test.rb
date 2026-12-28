# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class AlbumTest < Minitest::Test
  include Rostrum

  def setup
    @folder = Dir.mktmpdir("rostrum-asobi-")
    @album = Rostrum::Asobi.const_get(:Album).new(@folder)
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_a_picture_finds_its_images_beside_the_page
    images = reel(dot(1), dot(2)).fetch("images")

    assert_equal [Dots.png(1), Dots.png(2)], images.map { File.binread(File.join(@folder, it.fetch("src"))) }
  end

  def test_an_image_in_the_window_of_a_clip_is_kept_too
    lit = Styled.new(Look.new(effects: [Clip.new(dot(1))]), Rect.new(0.0, 0.0, 1.0, 1.0))

    assert_equal 1, reel(lit).fetch("images").size
    assert_equal 1, kept.size
  end

  def test_only_the_images_of_the_last_picture_are_kept
    reel(dot(1), dot(2))
    reel(dot(2), dot(3))

    assert_equal [Dots.png(2), Dots.png(3)].sort, kept.sort
  end

  def test_images_dont_count_toward_what_a_reel_holds
    large = Dots.png(1) + ("\0" * 15_000_001)

    assert_equal 1, reel(dot(1).with(png: large)).fetch("images").size
  end

  private def reel(*pictures) = ::Asobi::Reel.of(@album.art(Group.new(pictures:)))

  private def dot(red) = Image.new(png: Dots.png(red), x: red.to_f, y: 0.0, width: 1.0, height: 1.0)

  private def kept = Dir[File.join(@folder, "assets", "*")].map { File.binread(it) }
end
