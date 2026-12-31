# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "asobi"
require "asobi/live"
require_relative "moved"
require_relative "edits/script"

module Rostrum
  module Asobi
    module Edits
      LIST = Hash.new { |list, file| list[file] = {} }

      def self.add(file, edits) = LIST[file].merge!(edits)

      def self.apply(path, js) = File.basename(path).then { Script.new(it, js).edited(LIST[it]) }

      def self.check = LIST.each_key { ::Asobi::Reel.inline_js(File.join(File.dirname(::Asobi::Reel::PLAYER), it)) }

      module Player
        def inline_js(path)
          Edits.apply(path, super)
        rescue KeyError => error
          raise Moved.new(File.basename(path), error.key)
        end
      end

      module Serve
        private def web_file(socket, address)
          path, type = ::Asobi::Live::WEB_FILES[address]
          return super unless ::Asobi::Reel::PAINTER.include?(path)

          respond(socket, "200 OK", type, ::Asobi::Reel.inline_js(path).b)
        end
      end

      ::Asobi::Reel.singleton_class.prepend(Player)
      ::Asobi::Live::Server.prepend(Serve)
      private_constant :LIST, :Player, :Serve
    end
    private_constant :Edits
  end
end
