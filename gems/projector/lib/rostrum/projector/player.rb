# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Player < Data.define(:screening)
      def self.of(film, score) = refusing(ArgumentError) { new(Rostrum::Asobi::Screening.new(film:, score:)) }

      def self.refusing(fault)
        yield
      rescue fault => error
        raise Refusal, "asobi can't show this film, live or on a page: #{error.message}."
      end

      def show = drawn(&:show)

      def save(path) = drawn { it.save(path) }

      private def drawn = Player.refusing(Rostrum::Asobi::Undrawable) { yield screening }
    end
    private_constant :Player
  end
end
