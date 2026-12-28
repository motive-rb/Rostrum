# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Jobs < Data.define(:options)
      KINDS = { render: -> (_) { Render }, still: -> (typed) { Photograph.new(Moment, typed) }, sheet: -> (typed) { Photograph.new(Moments, typed) } }.freeze
      ALONE = "--camera chooses the camera for --render, --still, or --sheet, so it goes with one of them."
      MANY = "--render, --still, and --sheet each say what to make, so a command has one of them."

      def chosen = (asked.size > 1) ? raise(Refusal, MANY) : asked.first || show

      private def asked = KINDS.filter_map { |flag, job| job.call(options[flag]) if options.key?(flag) }

      private def show = options.key?(:camera) ? raise(Refusal, ALONE) : Show
    end

    module Show
      def self.carry_out(booth, _camera) = booth.show
    end

    module Render
      def self.carry_out(booth, camera) = booth.shoot(camera)
    end
  end
end
