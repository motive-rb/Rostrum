# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/signatures"

class SignaturesTest < Minitest::Test
  def test_the_public_files_leave_out_the_private_ones = in_folder("sig/till.rbs", "sig/till/drawer.rbs", "sig/_internal/till/coin.rbs") do |signatures|
    assert_equal ["sig/till.rbs", "sig/till/drawer.rbs"], signatures.public_files
    assert_predicate signatures, :hidden?
  end

  def test_signatures_without_an_internal_folder_hide_nothing = in_folder("sig/till.rbs") { |signatures| refute_predicate signatures, :hidden? }

  private def in_folder(*paths) = Dir.mktmpdir("gate-signatures-") do |root|
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), "")
    end
    yield Gate::Signatures.new(root:, folder: "sig")
  end
end
