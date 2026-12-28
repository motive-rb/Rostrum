# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Tab
      def initialize(chrome, page, width, height)
        @chrome = chrome
        @session = chrome.call("Target.attachToTarget", targetId: chrome.call("Target.createTarget", url: "about:blank").fetch("targetId"), flatten: true).fetch("sessionId")
        command("Emulation.setDeviceMetricsOverride", width:, height:, deviceScaleFactor: 1, mobile: false)
        command("Page.enable")
        load(page)
      end

      def draw(reel) = run("draw", reel)

      def measure(reel) = run("measure", reel)

      def screenshot = command("Page.captureScreenshot", format: "png").fetch("data").unpack1("m0")

      private def load(page)
        command("Page.navigate", url: "file://#{File.expand_path(page)}")
        @chrome.until_message { it["method"] == "Page.loadEventFired" }
      end

      private def run(function, reel) = Outcome.new(command("Runtime.evaluate", expression: "#{function}(#{::Asobi::Reel.json(reel)})", awaitPromise: true, returnByValue: true)).value

      private def command(method, **) = @chrome.call(method, @session, **)
    end
    private_constant :Tab

    class Outcome < Data.define(:answer)
      def value = thrown ? raise(ArgumentError, reason) : answer.dig("result", "value")

      private def thrown = answer["exceptionDetails"]

      private def reason = thrown.dig("exception", "description").lines(chomp: true).first
    end
    private_constant :Outcome
  end
end
