# frozen_string_literal: true

require_relative "test_helper"

class TestBuntai < Minitest::Test
  PROHIBITED = /(です|ます|である|ください)/
  REQUIRED = /(候|也|べし|給え)/

  def test_error_messages_have_required_style
    constants = Seimi.constants.grep(/\AMSG_/)

    refute_empty constants
    constants.each do |constant|
      value = Seimi.const_get(constant)
      refute_match PROHIBITED, value
      assert_match REQUIRED, value
    end
  end

  def test_readme_body_uses_required_style
    readme = File.read(File.expand_path("../README.md", __dir__), encoding: "UTF-8")
    body = readme.gsub(/```.*?```/m, "")

    refute_match PROHIBITED, body
  end
end
