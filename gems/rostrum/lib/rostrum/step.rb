# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  # One step of a path, read from a command that another gem made.
  class Step < Data.define(:name, :numbers)
    # Each step, and how many numbers follow its name.
    COUNTS = { move: 2, line: 2, cubic: 6, close: 0 }.freeze

    def self.keep(commands) = Kept.value(all(commands))

    def self.all(commands)
      raise ArgumentError, "A path takes an Array of commands, not #{Slot.found(commands)}" unless commands.is_a?(Array)

      commands.each_with_index { |command, index| check(command, index) }
    end

    def self.check(command, index) = of(command).known? || raise(ArgumentError, "A path takes [:move, x, y], [:line, x, y], [:cubic, x1, y1, x2, y2, x, y], and [:close], and command #{index} is #{command.inspect}")

    def self.of(command) = command.is_a?(Array) ? new(command.first, command.drop(1)) : new(nil, [])

    def known? = counted? && real?

    private def counted? = COUNTS[name] == numbers.size

    private def real? = numbers.all? { Kept.real?(it) }

    private_class_method :check, :of
  end
  private_constant :Step
end
