# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[clock wave stretch sheet].each { require_relative it }

module Rostrum
  class Film < Data.define(:seconds, :stage, :scene, :fps, :score)
    def initialize(seconds:, stage:, scene:, fps: 60, score: nil) = super

    def count = (seconds * fps).round

    def times = (0...count).lazy.map { Clock.new(fps).time(it) } #: Enumerator::Lazy[Float, void]

    def pictures = times.map { scene.at(it) }

    def shoot(camera, &) = camera.shoot(stage, pictures, &)

    def still(camera, time) = enum_for(:shoot_at, camera, time).first

    def stretch(from, to) = Stretch.new(self, from, to).cut

    def sheet(*times) = Sheet.new(stage, times.map { scene.at(it) }).picture

    private def shoot_at(camera, time, &) = camera.shoot(stage, [scene.at(time)], &)
  end
end
