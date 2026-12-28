# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lib/gate/surface"

desc "Fail when Steep finds a type error in a package (Steepfile has a target for each)"
task :steep do
  sh "bundle", "exec", "steep", "check"
end

# No gem lists Galley, so Rostrum's own target of the Steepfile can't see
# the seam between them. tasks/seams/Steepfile loads the signatures of
# Rostrum and Galley together and checks the seam.
desc "Fail when Rostrum's metrics stop meeting what Galley's Type takes"
task :seams do
  sh "bundle", "exec", "steep", "check", "--steepfile=tasks/seams/Steepfile"
end

namespace :rbs do
  desc "Validate each package's signatures, with those of the repository's gems and the libraries its manifest lists"
  task :validate do
    PACKAGES.each do |package|
      dependencies = package.dependencies
      sh "bundle", "exec", "rbs", *dependencies.libraries.flat_map { ["-r", it] }, *dependencies.signatures.flat_map { ["-I", it] }, "validate"
    end
  end
end

# RBS has no visibility for a class, so the signatures of a gem's private
# classes are under its sig/_internal/, which the documentation site leaves out
# too (the gem's .config/rdoculous/config.kdl).
desc "Fail when a signature isn't where its class's visibility puts it, or a gem's public signatures don't validate alone"
task :surface do
  PACKAGES.select { Gate::Dependencies.gem(it) }.each do |package|
    dependencies = package.dependencies
    require Gate::Dependencies.gem(package).tr("-", "/")
    surface = Gate::Surface.new(home: File.expand_path("../#{package.lib}/", __dir__), signatures: package.signatures.files.to_h { [it, File.read(it)] })
    faults = surface.faults
    abort faults.join("\n") unless faults.empty?
    sh "bundle", "exec", "rbs", *dependencies.libraries.flat_map { ["-r", it] }, *dependencies.public_signatures.flat_map { ["-I", it] }, "validate"
  end
end

namespace :docs do
  PACKAGES.each do |package|
    # RDoc reads the current folder when it is given no folder, so the task
    # skips RDoc for a package with nothing to document.
    desc "Fail when a public class, module, constant, or method of #{package.path} has no doc comment"
    task package.name do
      folders = package.documented
      next puts "#{package.path} has no lib/ or sig/ to document" if folders.empty?

      # The doc comments live in sig/, beside the signatures, so RDoc reads
      # both, and counts what sig/ documents. With --dry-run, RDoc only
      # reports, and writes nothing.
      sh "bundle", "exec", "rdoc", "--dry-run", "--quiet", "--coverage-report", *folders
    end
  end
end
