# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "zlib"
require "test_helper"

# Three short films drew their pictures with asobi. films.json.gz records,
# for every tenth of a second of each, its picture as Rostrum's pictures
# (each different picture once), with every word's letters made x's and
# every image a gray PNG of its size, and the SHA-256 of the Canvas reel
# that the films' own code and asobi built of the same picture. Written
# with the Writer, each picture builds the same reel.
class FilmsTest < Minitest::Test
  RECORDED = JSON.parse(Zlib.gunzip(File.binread(File.join(__dir__, "films.json.gz"))))

  # A recorded value as the value it was.
  def self.value(plain) = case plain
    when Array then plain.map { value(it) }
    when Hash then plain.key?("type") ? picture(plain) : (plain["png"]&.unpack1("m0") || plain.fetch("symbol").to_sym)
    else plain
  end

  def self.picture(plain) = Rostrum.const_get(plain.fetch("type")).new(**plain.except("type").to_h { |name, field| [name.to_sym, value(field)] })

  def self.digest(picture, background)
    art = Rostrum::Asobi::Writer.art(picture).move(left: 960, up: 540)
    Digest::SHA256.hexdigest(JSON.generate(Recorded.new(Asobi::Reel.of(art, on: background, paper: [1920, 1080], controls: false)).reel, max_nesting: false))
  end

  # A reel as the films recorded it, with asobi 0.4.0. An image was whole in its
  # shape then, by its box, and had the look around it, which is a black fill in
  # the films. asobi 0.5 has a table of images and a look for their own colors.
  # asobi 0.4.0 also cut an effect on words to the box that it guessed for them.
  # 0.5.3 leaves more room, for the widest letters: a fifth of the words' size more
  # on each side for each letter, and as much above and below, and then a tenth of
  # it all.
  class Recorded < Data.define(:now)
    OWN = { "own" => true }.freeze

    ROOM = 0.2 * 1.1

    def reel = now.key?("images") ? now.except("images").merge("looks" => looks - [OWN], "shapes" => now["shapes"].map { shape(*it) }, "scene" => node(now["scene"])) : now.merge("scene" => snug(now["scene"]))

    private def looks = now["looks"]

    private def shape(kind, *numbers) = (kind == "image") ? image(*numbers) : [kind, *numbers]

    private def image(number, width, height) = ["image", -width / 2, -height / 2, width, height, now["images"][number]["src"]]

    private def node(node) = (node.first == "draw") ? [*node.first(2), look(node.last)] : node.map { it.is_a?(Array) ? node(it) : it }

    # +node+, with each look that has words alone in it cut to their box.
    private def snug(node)
      return node.map { it.is_a?(Array) ? snug(it) : it } unless node.first == "look" && node[1].key?("region")

      words = words_in(node.last)
      words ? [*node.first, node[1].merge("region" => cut(node[1]["region"], *words[1, 2])), node.last] : node
    end

    private def words_in(node) = (node.first == "move") ? words_in(node.last) : (now["shapes"][node[1]] if node.first == "draw" && now["shapes"][node[1]].first == "text")

    private def cut(region, string, size)
      left, top, width, height = region
      across, down = [string.size, 1].map { it * size * ROOM }
      [left + across, top + down, width - (2 * across), height - (2 * down)].map { ::Asobi::Canvas.num(it) }
    end

    private def look(number) = (looks - [OWN]).index((looks[number] == OWN) ? { "fill" => now["colors"].index([0, 0, 0, 1]) } : looks[number])
  end

  RECORDED.each do |name, film|
    define_method(:"test_every_tenth_of_a_second_of_#{name.tr(' ', '_')}_builds_the_reel_its_code_did") do
      digests = film.fetch("pictures").map { FilmsTest.digest(FilmsTest.value(it), film.fetch("background")) }

      assert_equal(film.fetch("frames").map { |time, _, digest| [time, digest] }, film.fetch("frames").map { |time, index, _| [time, digests.fetch(index)] })
    end
  end
end
