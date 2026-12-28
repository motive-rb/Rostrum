# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Chrome driven over --remote-debugging-pipe: reads NUL-separated
# JSON commands on fd 3 and answers on fd 4, or on the Windows handles that
# --remote-debugging-io-pipes gives, NUL-terminated, as Chrome does,
# loading a page fires Page.loadEventFired, and each screenshot is a numbered
# "PNG", and the page's measurements are a fixed few numbers. It notes its
# arguments and each command, as JSON lines, in the file its first argument
# names, and "exited" when its commands end. It fails at once when that name has
# "broken" in it, as a Chrome that won't start does, and answers each script
# with an exception when that name has "throws" in it. It can read an image
# unless its file says that it can't. A file that is there keeps what Chrome
# noted before.
require "json"

log = ARGV.shift
exit 1 if log.include?("broken")
handles = ARGV.grep(/\A--remote-debugging-io-pipes=/).flat_map { it.split("=").last.split(",").map(&:to_i) }
unless handles.empty?
  require "fiddle"
  open_handle = Fiddle::Function.new(Fiddle.dlopen("ucrtbase.dll")["_open_osfhandle"], [Fiddle::TYPE_INTPTR_T, Fiddle::TYPE_INT], Fiddle::TYPE_INT)
end
reading, writing = handles.empty? ? [3, 4] : handles.zip([File::RDONLY, File::WRONLY]).map { |handle, mode| open_handle.call(handle, mode | File::BINARY) }
commands = IO.new(reading, "rb")
answers = IO.new(writing, "wb")
notes = File.open(log, "a")
notes.sync = true
notes.puts JSON.generate(ARGV)
shots = 0
answer = -> (message) { answers.write(JSON.generate(message), "\0") && answers.flush }
measured = { result: { value: { width: 30, ascent: 9, descent: 2, cap_height: 6.5 } } }
thrown = { result: {}, exceptionDetails: { exception: { description: "EncodingError: The source image cannot be decoded.\n    at draw" } } }
folder = ARGV.grep(/\A--user-data-dir=/).first&.delete_prefix("--user-data-dir=")
unread = -> (reel) { reel.fetch("images", []).map { it.fetch("src") }.select { File.read(File.join(folder, it)) == "unreadable" } }
drawn = -> (script) { { result: { value: unread.call(JSON.parse(script[/\Adraw\((.*)\)\z/m, 1])) } } }
ran = -> (script) { script.start_with?("draw") ? drawn.call(script) : measured }
results = {
  "Target.createTarget" => -> (_) { { targetId: "tab" } },
  "Target.attachToTarget" => -> (_) { { sessionId: "session" } },
  "Page.captureScreenshot" => -> (_) { { data: ["PNG #{shots += 1}"].pack("m0") } },
  "Runtime.evaluate" => -> (params) { log.include?("throws") ? thrown : ran.call(params.fetch("expression")) },
}
while (line = commands.gets("\0", chomp: true))
  command = JSON.parse(line)
  notes.puts JSON.generate(command.slice("method", "params", "sessionId"))
  answer.call({ method: "Target.targetCreated" })
  answer.call({ id: command.fetch("id"), result: results.fetch(command.fetch("method"), -> (_) { {} }).call(command.fetch("params", {})) })
  answer.call({ method: "Page.loadEventFired" }) if command.fetch("method") == "Page.navigate"
end
notes.puts JSON.generate("exited")
