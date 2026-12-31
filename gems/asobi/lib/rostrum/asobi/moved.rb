# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "asobi"

module Rostrum
  module Asobi
    class Moved < RuntimeError
      def initialize(name, old) = super("rostrum-asobi draws with asobi 0.5.3's player, and can't with that of asobi #{::Asobi::VERSION}, whose #{name} differs at #{old.strip}")
    end
  end
end
