# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum-core_graphics"
  spec.version = "0.2.1"
  spec.authors = ["setdef"]
  spec.summary = "A camera for Rostrum that draws films with Apple's Core Graphics and Core Text on macOS, through Step"
  spec.homepage = "https://github.com/motive-rb/Rostrum"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  spec.add_dependency "rostrum", "~> 0.2", ">= 0.2.3"
  spec.metadata["rubygems_mfa_required"] = "true"
end
