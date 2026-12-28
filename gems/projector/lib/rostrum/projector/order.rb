# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "jobs"

module Rostrum
  class Projector
    class Refusal < StandardError; end
    private_constant :Refusal

    class Order < Data.define(:job, :camera, :folder, :chrome)
      def self.parse(arguments, cameras)
        options = {} #: Hash[Symbol, untyped]
        Flags.new(cameras).read(arguments, options)
        of(options).tap { it.check(cameras) }
      end

      def self.of(options) = new(job: Jobs.new(options).chosen, camera: options[:camera], folder: options.fetch(:output, "out"), chrome: options[:chrome])

      def check(cameras) = cameras.include?(shooter) || raise(Refusal, "There's no camera named #{camera}. The cameras are #{cameras.join(', ')}.")

      def shooter = camera || "asobi"

      def carry_out(feature, catalog) = job.carry_out(booth(feature, catalog), shooter)

      private def booth(feature, catalog) = feature.booth(folder, catalog.lineup(chrome))
    end
    private_constant :Order
  end
end
