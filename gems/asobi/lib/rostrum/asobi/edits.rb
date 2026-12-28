# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "asobi"
require "asobi/live"

module Rostrum
  module Asobi
    module Edits
      LIST = Hash.new { |list, file| list[file] = {} }

      def self.add(file, edits) = LIST[file].merge!(edits)

      def self.apply(path, js) = Script.new(File.basename(path), js).edited

      def self.check = LIST.each_key { ::Asobi::Reel.inline_js(File.join(File.dirname(::Asobi::Reel::PLAYER), it)) }

      class Script < Data.define(:name, :text)
        def edited
          script = self #: Script
          LIST[name].reduce(script) { |edited, (old, new)| edited.edit(old, new) }.text
        end

        def edit(old, new) = once?(old) ? replaced(old, new) : raise(Moved.new(name, old))

        def replaced(old, new) = with(text: text.sub(old) { new })

        def once?(old) = text.scan(old).size == 1
      end

      module Player
        def inline_js(path) = Edits.apply(path, super)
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
      private_constant :LIST, :Script, :Player, :Serve
    end
    private_constant :Edits

    class Moved < RuntimeError
      def initialize(name, old) = super("rostrum-asobi draws with asobi 0.5.1's player, and can't with that of asobi #{::Asobi::VERSION}, whose #{name} differs at #{old.strip}")
    end
  end
end
