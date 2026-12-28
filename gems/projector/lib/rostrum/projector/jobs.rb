# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Jobs < Data.define(:options)
      ALONE = "--camera chooses the camera for --render, so it goes with --render"

      def chosen = options[:render] ? Render : show

      private def show = options.key?(:camera) ? raise(Refusal, ALONE) : Show
    end

    module Show
      def self.carry_out(booth, _camera) = booth.show
    end

    module Render
      def self.carry_out(booth, camera) = booth.shoot(camera)
    end
  end
end
