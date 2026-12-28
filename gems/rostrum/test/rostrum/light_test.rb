# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "test_helper"

# Colors as light, by formulas written here afresh.
module Sight
  # Oklab, as https://bottosson.github.io/posts/oklab/ gives it.
  CONES = [[0.4122214708, 0.5363325363, 0.0514459929], [0.2119034982, 0.6806995451, 0.1073969566], [0.0883024619, 0.2817188376, 0.6299787005]].freeze
  OKLAB = [[0.2104542553, 0.7936177850, -0.0040720468], [1.9779984951, -2.4285922050, 0.4505937099], [0.0259040371, 0.7827717662, -0.8086757660]].freeze

  def through(matrix, numbers) = matrix.map { |row| row.zip(numbers).sum { |weight, number| weight * number } }

  def oklab(light) = through(OKLAB, through(CONES, light).map { Math.cbrt(it) })

  # The hue of +light+ in degrees, and how far from gray it is.
  def hue(light)
    _, red, yellow = oklab(light)
    [Math.atan2(yellow, red) * 180 / Math::PI, Math.hypot(yellow, red)]
  end

  def assert_same_hue(one, other, delta) = assert_in_delta 0.0, ((hue(one).first - hue(other).first + 180) % 360) - 180, delta

  def lightness(light) = oklab(light).first
end

class LightTest < Minitest::Test
  include Rostrum
  include Sight

  # How much lightness rounding each amount to a whole level can add or take away.
  ROUNDING = 0.002

  def test_every_level_survives_the_trip = (0..255).each { |level| assert_equal Color.new(level, 255 - level, level), Color.of_light(*Color.new(level, 255 - level, level).light) }

  def test_a_level_is_as_much_light_as_srgb_says = (0..255).each { |level| assert_in_delta srgb(level / 255.0), Color.new(level, 0, 0).light.first, 1e-15 }

  def test_a_level_between_two_is_light_too = assert_in_delta srgb(0.5), Color.new(127.5, 0, 0).light.first, 1e-15

  def test_light_is_from_0_to_1 = assert_equal [[0.0, 0.0, 0.0], [1.0, 1.0, 1.0]], [Color.new(0, -5, 0), Color.new(255, 300, 255)].map(&:light)

  # The digest was made on a Mac. The sines and powers of another system's C
  # library can differ in their last digit, so light is worked out without them.
  def test_a_levels_light_is_the_same_on_every_system = assert_equal "1eea59fce7e44bd7491311f5d2de3f44ff0e1448fdcec9f1f9d9d8282af21237", Digest::SHA256.hexdigest((0..255).map { Color.new(it, 0, 0).light.first }.pack("E*"))

  def test_two_lamps_make_twice_the_light
    lamp = Color.new(128, 64, 0)

    assert_equal Color.new(176, 90, 0), Color.of_light(*lamp.light.map { it + it })
  end

  def test_any_numbers_can_be_amounts = assert_equal [Color.new(255, 0, 188)] * 2, [Color.of_light(1, 0, 1r / 2), Color.of_light(1.0, 0.0, 0.5)]

  def test_an_amount_below_0_is_no_light = assert_equal Color.new(188, 0, 0), Color.of_light(0.5, -0.5, -1e-20)

  def test_an_amount_below_0_is_no_light_beside_one_thats_too_bright = assert_equal Color.of_light(2, 0, 0), Color.of_light(2, -3, 0)

  def test_light_has_no_opacity = assert_equal [Color.new(9, 9, 9).light, 1.0], [Color.new(9, 9, 9, 0.5).light, Color.of_light(0.5, 0.5, 0.5).alpha]

  def test_what_is_no_amount_is_refused
    assert_refused("Color.of_light's red takes a finite number, not a String") { Color.of_light("1", 0, 0) }
    assert_refused("Color.of_light's green takes a finite number, not Infinity") { Color.of_light(0, Float::INFINITY, 0) }
    assert_refused("Color.of_light's blue takes a finite number, not NaN") { Color.of_light(0, 0, Float::NAN) }
  end

  BRIGHT = { "red" => [1.0, 0.0, 0.0], "green" => [0.0, 1.0, 0.0], "blue" => [0.0, 0.0, 1.0], "yellow" => [1.0, 1.0, 0.0], "orange" => [1.0, 0.2, 0.0], "sky" => [0.1, 0.4, 1.0], "rose" => [1.0, 0.1, 0.3], "candlelight" => [1.0, 0.45, 0.12] }.freeze

  BRIGHT.each do |name, light|
    define_method(:"test_#{name}_thats_too_bright_keeps_its_hue_and_its_strongest_level") do
      [1.1, 1.5, 2].each do |times|
        color = Color.of_light(*light.map { it * times })

        assert_equal 255, color.to_h.values.take(3).max
        assert_same_hue light, color.light, 1.5
      end
    end

    define_method(:"test_#{name}_thats_too_bright_is_as_light_as_its_amounts_cut_off_at_1_and_then_nearer_to_white") do
      [1.1, 1.5, 2, 3, 9, 25].each do |times|
        amounts = light.map { it * times }
        below_white = (1 - lightness(amounts.map { it.clamp(0.0, 1.0) })) * 8 / (7 + times)

        assert_in_delta 1 - below_white, lightness(Color.of_light(*amounts).light), ROUNDING
      end
    end

    define_method(:"test_#{name}_is_nearer_to_white_the_brighter_it_is") do
      colorful = [1, 1.5, 2, 4, 8, 100].map { |times| hue(Color.of_light(*light.map { it * times }).light).last }

      assert_equal colorful.sort.reverse, colorful
      assert_operator colorful.last, :<, 0.1 * colorful.first
    end
  end

  def test_candlelight_thats_too_bright_still_shows_its_color
    colorful = [1, 1.5, 2].map { |times| hue(Color.of_light(*BRIGHT.fetch("candlelight").map { it * times }).light).last }

    assert_operator colorful[1], :>=, 0.5 * colorful[0]
    assert_operator colorful[2], :>=, 0.2 * colorful[0]
  end

  def test_a_little_too_bright_is_a_little_whiter = [Color.of_light(1, 0.5, 0), Color.of_light(1.001, 0.5, 0)].map { it.to_h.values }.transpose.each { |shown, brighter| assert_in_delta shown, brighter, 5 }

  def test_white_light_is_white_however_bright = assert_equal [Color.new(255, 255, 255)] * 3, [Color.of_light(1.5, 1.5, 1.5), Color.of_light(1e300, 1e300, 1e300), Color.of_light(1e9, 0, 0)]

  def test_another_lamp_never_makes_a_place_look_darker
    random = Random.new(42)
    1000.times do
      less = Array.new(3) { random.rand(3.0) }
      assert_no_darker less, less.map { it + (random.rand * random.rand(2)) }
    end
  end

  # Where a rule that goes by luminance darkens a place the most: the lamp that is
  # added has another hue, and colors of the same luminance aren't all as light.
  def test_a_lamp_of_another_hue_never_makes_a_place_look_darker
    assert_no_darker [0.124, 1.575, 1.576], [0.124, 1.575, 2.359]
    assert_no_darker [2.635, 2.636, 0], [3.556, 2.636, 0]
    assert_no_darker [0.994, 1.001, 1.001], [0.994, 1.001, 1.97]
  end

  def test_turning_a_lamp_up_never_makes_a_place_look_darker
    lamps = BRIGHT.values.map { |light| (1..60).map { |tenths| light.map { it * tenths / 10 } } }

    lamps.each { |steps| steps.each_cons(2) { |less, more| assert_no_darker less, more } }
  end

  private def assert_no_darker(less, more)
    darker, lighter = [less, more].map { lightness(Color.of_light(*it).light) }

    assert_operator lighter, :>=, darker - (2 * ROUNDING), "#{less} and then #{more}"
  end

  private def srgb(value) = (value <= 0.04045) ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4

  private def assert_refused(said, &) = assert_includes(assert_raises(ArgumentError, &).message, said)
end

class MixTest < Minitest::Test
  include Rostrum
  include Sight

  NAVY = Color.new(0, 0, 128)
  ROSE = Color.new(255, 0, 128)
  BLACK = Color::BLACK
  WHITE = Color.new(255, 255, 255)

  def test_a_mix_goes_from_one_color_to_the_other = assert_equal [NAVY, ROSE], [NAVY.mix(ROSE, 0), NAVY.mix(ROSE, 1)]

  def test_an_amount_beyond_either_color_is_that_color = assert_equal [NAVY, ROSE], [NAVY.mix(ROSE, -0.2), NAVY.mix(ROSE, 1.2)]

  def test_a_mix_is_the_same_from_either_side = assert_equal NAVY.mix(ROSE, 0.25), ROSE.mix(NAVY, 0.75)

  def test_the_middle_of_black_and_white_looks_halfway = assert_equal Color.new(99, 99, 99), BLACK.mix(WHITE, 0.5)

  def test_a_mix_is_even_as_people_see_it
    ends = [NAVY, ROSE].map { oklab(it.light) }

    [0.2, 0.4, 0.5, 0.9].each do |amount|
      evenly = ends.transpose.map { |one, other| one + ((other - one) * amount) }
      evenly.zip(oklab(NAVY.mix(ROSE, amount).light)).each { |wanted, found| assert_in_delta wanted, found, 0.003 }
    end
  end

  def test_a_gray_stays_gray_between_grays = (0..10).each { |tenths| assert_equal 1, Color.new(20, 20, 20).mix(Color.new(230, 230, 230), tenths / 10.0).to_h.values.take(3).uniq.size }

  # Between green and blue in Oklab are colors that sRGB doesn't have.
  def test_a_mix_that_cant_be_shown_keeps_its_hue_and_lightness_and_is_grayer
    green, blue = [Color.new(0, 255, 0), Color.new(0, 0, 255)]
    wanted = [green, blue].map { through(CONES, it.light).map { |cone| Math.cbrt(cone) } }.transpose.map { it.sum / 2 }
    found = through(CONES, green.mix(blue, 0.5).light).map { Math.cbrt(it) }
    lightness, red, yellow = through(OKLAB, wanted)
    shown_lightness, shown_red, shown_yellow = through(OKLAB, found)

    assert_in_delta lightness, shown_lightness, 0.003
    assert_in_delta Math.atan2(yellow, red), Math.atan2(shown_yellow, shown_red), 0.02
    assert_operator Math.hypot(shown_yellow, shown_red), :<, Math.hypot(yellow, red)
  end

  def test_a_mix_can_be_as_light_mixes = assert_equal [Color.new(188, 188, 188), Color.new(188, 0, 128)], [BLACK.mix(WHITE, 0.5, as: :light), NAVY.mix(ROSE, 0.5, as: :light)]

  def test_opacities_mix_evenly_whichever_way_colors_do = %i[seen light].each { |as| assert_in_delta 0.3, NAVY.with(alpha: 0.2).mix(ROSE.with(alpha: 0.6), 0.25, as:).alpha }

  def test_opaque_colors_make_opaque_ones = 101.times { assert_equal 1.0, NAVY.mix(ROSE, it / 100.0).alpha }

  def test_a_color_counts_for_as_much_as_it_is_opaque
    assert_equal ROSE.with(alpha: 0.75), ROSE.mix(BLACK.with(alpha: 0), 0.25)
    assert_equal NAVY.mix(ROSE, 0.75).with(alpha: 0.4), NAVY.with(alpha: 0.2).mix(ROSE.with(alpha: 0.6), 0.5)
  end

  def test_clear_colors_mix_too = assert_equal NAVY.mix(ROSE, 0.5).with(alpha: 0), NAVY.with(alpha: 0).mix(ROSE.with(alpha: 0), 0.5)

  def test_a_mix_is_the_same_on_every_system
    mixes = (0..255).step(15).flat_map { |level| [Color.new(level, 90, 255 - level).mix(Color.new(200, level, 30), 0.3), Color.of_light(level / 50.0, 0.7, 0.1)] }

    assert_equal "2f748c7a2dbba7299138178980ab2b2d4b12ea76b9b122b4b9985ab3f0024e93", Digest::SHA256.hexdigest(mixes.flat_map { it.to_h.values }.pack("E*"))
  end

  # The C library of each system can answer a cube root that differs in its last
  # digits. No color shows such a difference often enough for a test to meet it.
  def test_a_cube_root_is_the_same_whichever_one_near_it_the_c_library_answers
    root = Rostrum.const_get(:Optics)::Root

    [1e-9, 0.027, 0.3, 1.0, 5.0].each do |number|
      near = [Math.cbrt(number) * (1 - 1e-15), Math.cbrt(number), Math.cbrt(number) * (1 + 1e-15)]

      assert_equal [root.cube(number)] * 3, near.map { root.largest(number, it) }
      assert_in_delta Math.cbrt(number), root.cube(number), 1e-15
    end
  end

  def test_a_trace_of_a_color_mixes_as_black_does = assert_equal BLACK.mix(ROSE, 0.5), Color.new(1e-320, 0, 0).mix(ROSE, 0.5)

  def test_what_doesnt_mix_is_refused
    assert_refused("Color's mix takes a Rostrum::Color, not a String") { NAVY.mix("rose", 0.5) }
    assert_refused("Color's mix takes a finite number, not nil") { NAVY.mix(ROSE, nil) }
    assert_refused("Color's mix, as:, takes :seen or :light, not :paint") { NAVY.mix(ROSE, 0.5, as: :paint) }
  end

  private def assert_refused(said, &) = assert_includes(assert_raises(ArgumentError, &).message, said)
end
