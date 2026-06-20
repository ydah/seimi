# frozen_string_literal: true

require "open3"
require "rbconfig"
require_relative "test_helper"

class TestCLI < Minitest::Test
  EXE = File.expand_path("../exe/seimi", __dir__)

  def test_kaibou_success
    stdout, stderr, status = Open3.capture3(RbConfig.ruby, "-Ilib", EXE, "kaibou", "Ca(OH)2")

    assert_predicate status, :success?, stderr
    assert_includes stdout, "候"
    assert_includes stdout, "七十四"
  end

  def test_kaibou_error
    stdout, stderr, status = Open3.capture3(RbConfig.ruby, "-Ilib", EXE, "kaibou", "Xx")

    refute_predicate status, :success?, stdout
    assert_equal 1, status.exitstatus
    assert_includes stderr, "咎:"
  end
end
