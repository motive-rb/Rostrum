# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum-asobi"
  spec.version = "0.3.2"
  spec.authors = ["setdef"]
  spec.summary = "A camera for Rostrum that draws films with asobi in Chrome, and asobi's pictures as Rostrum's"
  spec.homepage = "https://github.com/motive-rb/Rostrum"
  spec.licenses = ["AGPL-3.0-or-later", "MIT-0"]
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  # This gem edits the scripts of asobi 0.5.1's player by their text, and reads
  # and writes its pictures by classes that its next minor release may change.
  # Where a later 0.5 differs at an edit, Asobi::Edits raises an error.
  spec.add_dependency "asobi", "~> 0.5.1"
  spec.add_dependency "rostrum", "~> 0.1"
  spec.metadata["rubygems_mfa_required"] = "true"
end
