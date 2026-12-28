# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "optparse"
require "rostrum/asobi"
%w[feature flags order chrome cameras lineup player output meter shift booth].each { require_relative "projector/#{it}" }

module Rostrum
  class Projector
    def initialize(name:, score:, cameras: {}, &film)
      @feature = Feature.new(name:, score:, film:)
      @cameras = Cameras.new(cameras)
    end

    def run(arguments)
      Flags.help?(arguments) ? help : carry_out(arguments)
    rescue Refusal => error
      refuse(error)
    end

    def render(camera, as:, output: "out") = @feature.booth(output, Lineup.new({})).render(camera, as:)

    private def help
      puts Flags.new(@cameras.names).help
      exit
    end

    private def carry_out(arguments) = Order.parse(arguments, @cameras.names).carry_out(@feature, @cameras)

    private def refuse(refusal)
      # The live view runs the film's code again at each save, and shows what
      # that raises on its page. An exit there would hide the reason.
      raise refusal if ::Asobi::Sketch.evaluating?

      # Kernel#warn goes through Warning, which ruby -W0 silences.
      $stderr.print(refusal.message, "\n")
      exit 1
    end
  end
end
