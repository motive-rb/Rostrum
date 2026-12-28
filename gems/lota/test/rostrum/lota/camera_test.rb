# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require "test_helper"

# What the camera asks of Lota's graphics, through a stand-in for Lota,
# which draws only in a game's window.
class CameraTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(4, 2, Color.new(red: 51, green: 0, blue: 255))
  RED = Color.new(red: 255, green: 0, blue: 0)
  WHITE = Color.new(red: 255, green: 255, blue: 255)
  # A blur of no way at all.
  SHARP = { blur: [0.0, 0.0] }.freeze
  # LÖVE's terms for what keeps a canvas by the alpha of what is laid on it.
  WINDOW = %i[add add zero zero srcalpha srcalpha].freeze
  SQUARE = Rect.new(0.0, 0.0, 2.0, 2.0)
  FONT_FILE = File.join(Dir.mktmpdir("rostrum-lota-"), "Menlo.ttf").tap { File.binwrite(it, "font") }
  MENLO = Font.new(family: "Menlo", size: 46.0)
  Minitest.after_run { FileUtils.rm_rf(File.dirname(FONT_FILE)) }

  def setup = @lota = StandInLota.new

  def test_each_frame_is_the_canvass_pixels_raw
    frames = []
    shoot(Group.new(pictures: []), Group.new(pictures: [])) { frames << it }

    assert_equal [Frame.new(4, 2, :rgba, "\x7F".b * 32)] * 2, frames
  end

  def test_a_frame_is_drawn_on_a_canvas_over_the_stages_backdrop
    expected = [
      [:push, :all],
      [:origin],
      *on(StandInLota::Canvas.new(4, 2, msaa: 8)),
      [:color=, [0.2, 0.0, 1.0, 1.0]],
      [:polygon, :fill, [0.0, 0.0, 4.0, 0.0, 4.0, 2.0, 0.0, 2.0]],
      [:pop],
]

    assert_equal expected, shoot(Group.new(pictures: []))
  end

  def test_a_shape_is_filled_black_unless_told = assert_equal [[:color=, [0.0, 0.0, 0.0, 1.0]], [:polygon, :fill, [0.0, 0.0, 2.0, 0.0, 2.0, 2.0, 0.0, 2.0]]], draw(SQUARE)

  def test_a_line_is_drawn_round_the_shape_at_its_width
    square = Rect.new(10.0, 10.0, 20.0, 20.0)

    assert_equal [true, true, false, false], painted(line(square, 6.0), [7.1, 20.0], [12.9, 20.0], [6.9, 20.0], [13.1, 20.0])
  end

  # A corner at 10, 10, and points as far from it as a corner that came to a point
  # would be, and as near as a round one is.
  def test_a_lines_corners_are_round = assert_equal [false, true], painted(line(Rect.new(10.0, 10.0, 20.0, 20.0), 6.0), [7.5, 7.5], [8.0, 8.0])

  def test_a_lines_ends_are_round
    path = Path.new(commands: [[:move, 10.0, 10.0], [:line, 30.0, 10.0]])

    assert_equal [true, false, false], painted(line(path, 6.0), [32.9, 10.0], [33.1, 10.0], [32.5, 12.5])
  end

  def test_a_line_that_goes_nowhere_is_a_dot = assert_equal [true, true, false], painted(line(Path.new(commands: [[:move, 10.0, 10.0], [:line, 10.0, 10.0]]), 6.0), [10.0, 12.5], [12.5, 10.0], [12.5, 12.5])

  def test_a_move_draws_no_line = assert_empty polygons(line(Path.new(commands: [[:move, 10.0, 10.0]]), 6.0))

  # A triangle, closed, and then a line from where it started, as in SVG.
  def test_a_line_goes_on_from_the_start_of_a_closed_outline
    path = Path.new(commands: [[:move, 10.0, 10.0], [:line, 30.0, 10.0], [:line, 30.0, 30.0], [:close], [:line, 10.0, 30.0]])

    assert_equal [true, true, false], painted(line(path, 2.0), [20.0, 20.0], [10.0, 20.0], [20.0, 30.0])
  end

  # A dot around 0, 0 is as round at any size: the middles of its sides, which are
  # nearest to its middle, are a tenth of a pixel inside the circle at most.
  def test_a_lines_ends_are_as_round_at_any_size_that_a_matrix_gives_them
    off = [1.0, 30.0, 2000.0].map do |size|
      corners = polygons(Placed.new(Matrix.new(size, 0.0, 0.0, size, 0.0, 0.0), line(Path.new(commands: [[:move, 0.0, 0.0], [:line, 0.0, 0.0]]), 2.0))).last.each_slice(2)
      size * (1.0 - corners.each_cons(2).map { |from, to| Math.hypot(*from.zip(to).map(&:sum)) / 2.0 }.min)
    end

    assert_operator off.max, :<=, 0.1
  end

  def test_a_corner_has_no_more_steps_than_1024_however_large = assert_equal 4 * 1025, polygons(Placed.new(Matrix.new(1e9, 0.0, 0.0, 1e9, 0.0, 0.0), line(SQUARE, 1.0))).last.size

  # LÖVE's terms for marking where the line's sides are, however often, and then
  # painting there once.
  def test_a_see_through_line_is_painted_once_where_its_sides_overlap
    calls = draw(line(Path.new(commands: [[:move, 0.0, 0.0], [:line, 9.0, 9.0], [:line, 9.0, 0.0], [:line, 0.0, 9.0]]), 2.0))
    sides = calls.select { it.first == :polygon }.first(3)

    assert_equal [[:push, :all], [:color_mask=, [false] * 4], [:stencil_state=, [:replace, :always, 1]], *sides, [:color_mask=, [true] * 4], [:stencil_state=, [:zero, :notequal, 0]], *sides, [:pop]], calls.drop(1)
  end

  # LÖVE's terms for counting the outlines round each point, one way up and the
  # other way down, and then for painting where the count isn't 0, once.
  def test_a_path_is_painted_where_its_outlines_wind_round
    ring = [[:move, 0.0, 0.0], [:line, 6.0, 0.0], [:line, 6.0, 6.0], [:line, 0.0, 6.0], [:close], [:move, 2.0, 2.0], [:line, 2.0, 4.0], [:line, 4.0, 4.0], [:close]]
    outer = [:polygon, :fill, [0.0, 0.0, 6.0, 0.0, 6.0, 6.0, 0.0, 6.0]]
    inner = [:polygon, :fill, [2.0, 2.0, 2.0, 4.0, 4.0, 4.0]]
    marked = [[:color_mask=, [false] * 4], [:stencil_state=, [:incrementwrap, :always, 1]], outer, [:stencil_state=, [:decrementwrap, :always, 1]], inner]
    painted = [[:color_mask=, [true] * 4], [:stencil_state=, [:zero, :notequal, 0]], outer, inner]

    assert_equal [[:push, :all], *marked, *painted, [:pop]], draw(Path.new(commands: ring)).drop(1)
  end

  # Points all along the curve are a tenth of a pixel from the polygon at most.
  def test_a_curve_is_as_smooth_at_any_size_that_a_matrix_gives_it
    corners = [[0.0, 0.0], [0.0, 8.0], [6.0, 8.0], [6.0, 0.0]]
    path = Path.new(commands: [[:move, *corners.first], [:cubic, *corners.drop(1).flatten]])
    off = [1.0, 40.0, 900.0].map do |size|
      sides = polygons(Placed.new(Matrix.new(size, 0.0, 0.0, size, 0.0, 0.0), path)).last.each_slice(2).each_cons(2).to_a
      size * (0..200).map { |step| sides.map { |from, to| apart(on_curve(corners, step / 200.0), from, to) }.min }.max
    end

    assert_operator off.max, :<=, 0.1
  end

  def test_a_path_with_no_area_is_drawn_as_nothing = assert_empty polygons(Path.new(commands: [[:move, 0.0, 0.0], [:line, 2.0, 0.0], [:line, 1.0, 0.0], [:close]]))

  # One square in another, both drawn the same way round: the inner one is a hole
  # by the even-odd rule, and filled by the nonzero rule.
  def test_a_path_with_a_hole_is_drawn_otherwise_than_one_without
    square = -> (from, to) { [[:move, from, from], [:line, to, from], [:line, to, to], [:line, from, to], [:close]] }
    commands = square.call(0.0, 6.0) + square.call(2.0, 4.0)

    refute_equal(*%i[nonzero evenodd].map { asked(Path.new(commands:, fill_rule: it)) })
  end

  def test_an_open_line_is_drawn_otherwise_than_a_closed_one
    open = [[:move, 0.0, 2.0], [:line, 1.0, 3.0], [:line, 3.0, 0.0]]

    refute_equal(*[open, [*open, [:close]]].map { asked(in_look(Path.new(commands: it), fill: :none, stroke: RED)) })
  end

  def test_a_placed_picture_is_drawn_under_its_matrix
    calls = draw(Placed.new(Matrix.translation(5.0, 6.0), SQUARE))

    assert_equal [[:push], [:apply_transform, StandInLota::Transform.new([1.0, 0.0, 0.0, 5.0, 0.0, 1.0, 0.0, 6.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])]], calls.first(2)
  end

  def test_words_are_centered_on_their_point_between_their_lines
    calls = draw(Words.new(text: "ab", font: MENLO, x: 100.0, y: 50.0))

    assert_equal [:print, "ab", StandInLota::Font.new(["Menlo.ttf", 4], 46.0, 1.0), 90.0, 50.0 + 14.0 - 37.0], calls.last
  end

  def test_spaced_words_are_drawn_letter_by_letter = assert_equal [88.0, 100.0], draw(Words.new(text: "ab", font: MENLO.with(spacing: 2.0), x: 100.0, y: 50.0)).select { it.first == :print }.map { it[3] }

  def test_spaced_words_keep_their_fonts_kerning
    font = MENLO.with(spacing: 2.0)
    lefts = draw(Words.new(text: "AVA", font:, x: 100.0, y: 50.0)).select { it.first == :print }.map { it[3] }

    assert_equal [33.0, [83.5, 92.5, 104.5]], [camera.width("AVA", font), lefts]
  end

  def test_outlined_words_are_drawn_round_a_ring_as_wide_as_the_line
    lefts = draw(Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 4.0), Words.new(text: "a", font: MENLO, x: 100.0, y: 50.0))).select { it.first == :print }.map { it[3] }

    assert_equal [16, 97.0, 93.0], [lefts.size, lefts.max.round(6), lefts.min.round(6)]
  end

  # The ring's sixteen words overlap, so they are drawn opaque on a cel, which is
  # laid as opaque as the line.
  def test_a_see_through_line_round_words_is_as_opaque_everywhere
    picture = line(Words.new(text: "a", font: MENLO, x: 100.0, y: 50.0), 4.0, RED.with(alpha: 0.5))

    assert_equal [[[1, "a"]] * 16, [[0, 1, { color: [0.5] * 4 }]]], marks(picture).partition { it.last == "a" }
    assert_includes draw(picture), [:color=, [1.0, 0.0, 0.0, 1.0]]
  end

  def test_an_image_is_stretched_over_its_rectangle
    expected = [[:color=, [1.0, 1.0, 1.0, 1.0]], [:draw, StandInLota::Picture.new(["image.png", 3]), 1.0, 2.0, 0.0, 2.0, 2.0]]

    assert_equal expected, draw(Image.new(png: "png".b, x: 1.0, y: 2.0, width: 8.0, height: 4.0))
  end

  def test_an_image_is_kept_while_each_picture_has_it_and_then_freed
    still, *moving = Array.new(3) { Image.new(png: "p" * (it + 1), x: 0.0, y: 0.0, width: 1.0, height: 1.0) }
    calls = shoot(*moving.map { Group.new(pictures: [still, it]) }, SQUARE).filter_map do |name, image|
      { draw: -> { [:draw, image.data.last] }, release: -> { [:release, image.last] } }[name]&.call
    end

    assert_equal [[:draw, 1], [:draw, 2], [:draw, 1], [:draw, 3], [:release, 2], [:release, 1], [:release, 3]], calls
  end

  def test_an_opacity_fades_the_parts_as_one = assert_equal [[1, :fill], [1, :fill], [0, 1, { color: [0.5] * 4 }]], marks(Group.new(pictures: [SQUARE, SQUARE], look: Look.new(opacity: 0.5)))

  # A canvas holds colors that are times their alpha already, so it is laid so.
  def test_a_cel_is_clear_at_first_and_laid_where_it_was_drawn
    cel = StandInLota::Canvas.new(4, 2, msaa: 8)
    unmoved = StandInLota::Transform.new([1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])
    painted = [[:push, :all], [:origin], *on(cel), [:translate, 0, 0], [:push], [:apply_transform, unmoved], [:pop], [:pop]]
    laid = [[:push, :all], [:origin], [:blend_mode=, %i[alpha premultiplied]], [:color=, [0.5] * 4], [:draw, cel, 0.0, 0.0], [:pop]]

    assert_equal painted + laid, draw(in_look(Group.new(pictures: []), opacity: 0.5))
  end

  # The square on a cel as far beyond the frame as the shadow reaches, its alpha
  # blurred along one way onto another, and that along the other way onto the
  # frame, in the shadow's color, times its alpha.
  def test_a_shadow_is_the_shape_of_the_cel_in_its_color_moved
    shadow = Shadow.new(color: RED, right: 3.0, down: 4.0, blur: 2.0, opacity: 0.5)
    expected = [
      [1, :fill],
      [2, 1, { blur: [1.0, 0.0] }],
      [0, 2, { blur: [0.0, 1.0], color: [0.5, 0.0, 0.0, 0.5], at: [-61.0, -60.0] }],
      [0, 1, { at: [-64.0, -64.0] }],
]

    assert_equal expected, marks(in_look(SQUARE, effects: [shadow]))
  end

  def test_a_shadow_turns_and_grows_with_the_picture_it_is_on
    turned = Placed.new(Matrix.new(0.0, 2.0, -2.0, 0.0, 10.0, 0.0), in_look(SQUARE, effects: [Shadow.new(color: RED, right: 50.0, blur: 2.0)]))

    assert_equal [{ blur: [0.0, 2.0] }, { blur: [-2.0, 0.0], color: [1.0, 0.0, 0.0, 1.0], at: [-128.0, -28.0] }], marks(turned)[1, 2].map(&:last)
  end

  def test_a_blur_is_stretched_with_the_picture_it_is_on
    stretched = Placed.new(Matrix.new(3.0, 0.0, 0.0, 0.5, 0.0, 0.0), in_look(SQUARE, effects: [Shadow.new(color: RED, blur: 4.0)]))

    assert_equal [[6.0, 0.0], [0.0, 1.0]], marks(stretched)[1, 2].map { it.last.fetch(:blur) }
  end

  # Three deviations of 20, for each way of the frame, are 85 pixels.
  def test_a_cel_reaches_as_far_beyond_the_frame_as_its_blur = assert_equal({ at: [-128.0, -128.0] }, marks(in_look(SQUARE, effects: [Shadow.new(color: RED, blur: 40.0)])).last.last)

  def test_a_picture_is_as_far_from_the_corner_of_a_wider_cel_as_the_cel_is_wider
    cast = Placed.new(Matrix.translation(5.0, 6.0), in_look(SQUARE, effects: [Shadow.new(color: RED, blur: 1.0)]))

    assert_equal [[:translate, 64, 64], [:push], [:apply_transform, StandInLota::Transform.new([1.0, 0.0, 0.0, 5.0, 0.0, 1.0, 0.0, 6.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])]], draw(cast).drop_while { it != [:translate, 64, 64] }.first(3)
  end

  def test_a_shadow_with_no_blur_is_drawn_as_sharp_as_its_shape = assert_equal [[0.0, 0.0]] * 2, marks(in_look(SQUARE, effects: [Shadow.new(color: RED)]))[1, 2].map { it.last.fetch(:blur) }

  # The square, then the window's own cel, whose alpha keeps as much of the square.
  def test_a_clip_keeps_the_cel_where_its_window_is_painted
    window = Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 7.0), SQUARE)

    assert_equal [[1, :fill], [2, :fill], [1, 2, { blend: WINDOW }], [0, 1, {}]], marks(in_look(SQUARE, effects: [Clip.new(window)]))
  end

  def test_a_clip_holds_for_every_part_of_a_group_whatever_looks_they_have
    parts = [in_look(SQUARE, fill: RED), in_look(SQUARE, opacity: 0.5), in_look(SQUARE, effects: [Clip.new(SQUARE)])]
    on = marks(Group.new(pictures: parts, look: Look.new(effects: [Clip.new(SQUARE)]))).map(&:first)

    assert_equal [1, 2, 1, 2, 3, 2, 1, 2, 1, 0], on
  end

  def test_words_and_images_can_be_windows
    words = Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0)
    image = Image.new(png: "png".b, x: 0.0, y: 0.0, width: 1.0, height: 1.0)

    assert_equal [[2, "a"], [2, "image.png"]], marks(in_look(SQUARE, effects: [Clip.new(Group.new(pictures: [words, image]))]))[1, 2]
  end

  def test_a_window_takes_no_paint_from_the_looks_around_it = assert_equal [[1.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0]], draw(in_look(in_look(SQUARE, effects: [Clip.new(SQUARE)]), fill: RED)).select { it.first == :color= }.first(2).map(&:last)

  # Each effect has a cel round the one before it, and a cel is used again once it
  # is laid.
  def test_a_clip_after_a_shadow_cuts_the_shadow_too
    expected = [[2, :fill], [3, 2, SHARP], [1, 3, SHARP], [1, 2, {}], [2, :fill], [1, 2, { blend: WINDOW }], [0, 1, {}]]

    assert_equal expected, marks(in_look(SQUARE, effects: [Shadow.new(color: WHITE), Clip.new(SQUARE)]))
  end

  def test_a_shadow_after_a_clip_is_cast_by_what_the_clip_left
    expected = [[2, :fill], [3, :fill], [2, 3, { blend: WINDOW }], [1, 2, {}], [2, 1, SHARP], [0, 2, SHARP], [0, 1, {}]]

    assert_equal expected, marks(in_look(SQUARE, effects: [Clip.new(SQUARE), Shadow.new(color: WHITE)]))
  end

  # LÖVE's terms, for color and for alpha: the color drawn times the one there, and
  # the one there where nothing is drawn; then the color drawn where nothing is
  # there.
  def test_multiply_lays_the_cel_twice_once_on_what_is_there_and_once_where_nothing_is
    expected = [
      [1, :fill],
      [0, 1, { blend: %i[add add dstcolor zero oneminussrcalpha one] }],
      [0, 1, { blend: %i[add add oneminusdstalpha oneminusdstalpha one one] }],
]

    assert_equal expected, marks(in_look(SQUARE, blend: :multiply))
  end

  def test_add_lays_the_cel_on_as_light = assert_equal [[1, :fill], [0, 1, { blend: %i[add add one one one one] }]], marks(in_look(SQUARE, blend: :add))

  def test_a_group_blends_as_one_after_its_opacity_and_effects
    look = Look.new(opacity: 0.5, effects: [Clip.new(SQUARE)], blend: :add)

    assert_equal [[3, :fill], [3, :fill], [2, 3, { color: [0.5] * 4 }], [3, :fill], [2, 3, { blend: WINDOW }], [1, 2, {}], [0, 1, { blend: %i[add add one one one one] }]], marks(Group.new(pictures: [SQUARE, SQUARE], look:))
  end

  def test_the_cels_of_one_frame_are_used_again_for_the_next
    faded = in_look(SQUARE, opacity: 0.5, effects: [Shadow.new(color: RED, blur: 1.0), Shadow.new(color: RED, blur: 9.0)])
    shoot(faded)
    canvases = made(StandInLota::Canvas)
    camera.shoot(STAGE, [faded] * 3) { nil }

    assert_equal canvases * 2, made(StandInLota::Canvas)
  end

  def test_a_fonts_metrics_are_its_ascent_its_descent_below_the_baseline_and_the_height_of_its_capitals = assert_equal Metrics.new(ascent: 37.0, descent: 9.0, cap_height: 34.0), camera.metrics(MENLO)

  def test_the_height_of_the_capitals_is_in_pixels_not_in_the_displays_dots
    @lota = StandInLota.new(dpi_scale: 2.0)

    assert_equal Metrics.new(ascent: 37.0, descent: 9.0, cap_height: 34.5), camera.metrics(MENLO)
  end

  def test_the_width_of_text_is_the_width_the_words_are_centered_by = assert_equal [20.0, 24.0, 10.0], [camera.width("ab", MENLO), camera.width("ab", MENLO.with(spacing: 2.0)), camera.width("0", MENLO)]

  def test_words_stand_on_the_baseline_when_drawn_at_the_metrics_middle
    top = draw(Words.new(text: "ab", font: MENLO, x: 100.0, y: camera.metrics(MENLO).middle(300.0))).last.last

    assert_equal 300.0, top + camera.metrics(MENLO).ascent
  end

  def test_each_font_is_measured_once
    camera.metrics(MENLO)
    camera.metrics(MENLO)
    camera.width("a", MENLO)
    shoot(Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0))

    assert_equal [1, 1], [StandInLota::Font, StandInLota::Rasterizer].map { made(it).size }
  end

  private def camera = @camera ||= Rostrum::Lota::Camera.new(lota: @lota, fonts: { "Menlo" => FONT_FILE })

  private def shoot(*pictures, &frame)
    camera.shoot(STAGE, pictures, &frame || proc {})
    @lota.const_get(:Graphics).calls
  end

  # The calls that drew +picture+: after the backdrop, before the frame is read.
  private def draw(picture) = shoot(picture).drop(6)[0...-1]

  # The points of each polygon that draws +picture+, or marks where to.
  private def polygons(picture) = draw(picture).select { it.first == :polygon }.map(&:last)

  # Whether each of +points+ is in a polygon that draws +picture+, each of which
  # goes round clockwise and has no dent.
  private def painted(picture, *points)
    shapes = polygons(picture).map { |shape| shape.each_slice(2).to_a.then { it.zip(it.rotate) } }
    points.map { |x, y| shapes.any? { |sides| sides.all? { |(left, top), (right, bottom)| ((right - left) * (y - top)) >= ((bottom - top) * (x - left)) } } }
  end

  # The point at +time+ along the cubic Bézier curve of +corners+.
  private def on_curve(corners, time) = corners.one? ? corners.first : on_curve(corners.each_cons(2).map { |from, to| from.zip(to).map { |start, finish| start + ((finish - start) * time) } }, time)

  # How far +point+ is from the side between +from+ and +to+.
  private def apart(point, from, to)
    side, way = [to, point].map { |x, y| Complex(x - from[0], y - from[1]) }
    along = ((way * side.conj).real / side.abs2).clamp(0.0, 1.0)
    (way - (side * along)).abs
  end

  private def line(shape, width, stroke = RED) = in_look(shape, fill: :none, stroke:, stroke_width: width)

  # The calls that draw +picture+ in a Lota of its own.
  private def asked(picture)
    @lota = StandInLota.new
    @camera = nil
    draw(picture)
  end

  # The calls that send drawing to +canvas+, clear, with a stencil buffer like it.
  private def on(canvas) = [[:set_canvas, canvas, { depthstencil: canvas.dup.tap { it.options = { msaa: 8, format: :stencil8 } } }], [:clear]]

  private def in_look(picture, **look) = Styled.new(Look.new(**look), picture)

  private def made(kind) = @lota.const_get(:Graphics).made.grep(kind)

  # What drew +picture+.
  private def marks(picture) = Marks.of(draw(picture))
end
