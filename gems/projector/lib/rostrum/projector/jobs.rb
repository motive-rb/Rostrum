# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[seconds frames moment moments photograph cut].each { require_relative it }

module Rostrum
  class Projector
    class Jobs < Data.define(:options)
      KINDS = { render: -> { Jobs.render(it) }, still: -> { Photograph.new(Moment, it[:still]) }, sheet: -> { Photograph.new(Moments, it[:sheet]) } }.freeze
      MANY = "--render, --still, and --sheet each say what to make, so a command has one of them."
      APART = "--from and --to keep --render to a stretch of the film, so they go with --render."
      ALONE = "--camera chooses the camera for --render, --still, or --sheet, so it goes with one of them."

      def self.render(options) = part?(options) ? Cut.new(from: options.fetch(:from, "0"), to: options[:to]) : Render

      def self.part?(options) = options.key?(:from) || options.key?(:to)

      def chosen = (fault = self.fault) ? raise(Refusal, fault) : asked.first || Show

      def fault = { MANY => many?, APART => apart?, ALONE => alone? }.key(true)

      private def many? = asked.size > 1

      private def apart? = Jobs.part?(options) && !options.key?(:render)

      private def alone? = options.key?(:camera) && asked.empty?

      private def asked = KINDS.filter_map { |flag, job| job.call(options) if options.key?(flag) }
    end
    private_constant :Jobs

    module Show
      def self.carry_out(booth, _camera) = booth.show
    end
    private_constant :Show

    module Render
      def self.carry_out(booth, camera) = booth.shoot(camera)
    end
    private_constant :Render
  end
end
