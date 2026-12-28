# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Flags
      HELP = %w[-h --help].freeze
      USAGE = <<~TEXT.chomp
        Usage: %<command>s [--render | --still SECONDS] [--camera NAME] [--output DIR] [--chrome PATH]

        Examples:
          %<command>s                 Shows the film in asobi's live view, which follows each save of its code
          %<command>s --render        Writes the whole film
          %<command>s --still 7.25    Writes the frame that is on the screen at 7.25 seconds

        Options:
      TEXT
      MAKERS = [
        ["--render", "Writes the film's files: its score, and the asobi camera's video and page, or another camera's video"],
        ["--still SECONDS", "Writes a PNG of the film at that time"],
].freeze
      OTHERS = [
        ["--output DIR", "The folder for the files (out unless given)"],
        ["--chrome PATH", "The Google Chrome that the asobi camera runs"],
        ["-h", "--help", "Prints this help"],
].freeze

      def self.help?(arguments) = arguments.intersect?(HELP)

      def initialize(cameras) = @cameras = cameras

      def help = parser.help

      def read(arguments, options)
        none_left(parser.parse(arguments, into: options))
      rescue OptionParser::ParseError => error
        raise refusal(error.message)
      end

      private def none_left(rest) = rest.empty? || raise(refusal("#{rest.first} isn't an argument the command takes"))

      private def refusal(message) = Refusal.new("#{message}\n\n#{help.chomp}")

      private def parser
        OptionParser.new(usage) do |parser|
          flags.each { parser.on(*it) }
        end
      end

      private def usage = format(USAGE, command: File.basename($PROGRAM_NAME))

      private def flags = [*MAKERS, ["--camera NAME", "The camera that shoots, with --render or --still: #{@cameras.join(', ')} (asobi unless given)"], *OTHERS]
    end
  end
end
