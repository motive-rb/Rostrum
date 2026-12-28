# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Steps
    module_function def keep(commands) = Kept.value(started(all(commands)))

    module_function def all(commands)
      raise ArgumentError, "A path takes an Array of commands, not #{Slot.found(commands)}" unless commands.is_a?(Array)

      commands.each_with_index { |command, index| check(command, index) }
    end

    module_function def started(commands) = commands.tap { it.take(1).each { |opening| check_opening(opening) } }

    module_function def check_opening(command) = command.first == :move || raise(ArgumentError, "A path starts with [:move, x, y], and this one starts with #{command.inspect}")

    module_function def check(command, index) = Step.of(command).known? || raise(ArgumentError, "A path takes [:move, x, y], [:line, x, y], [:cubic, x1, y1, x2, y2, x, y], and [:close], and command #{index} is #{command.inspect}")
  end
  private_constant :Steps
end
