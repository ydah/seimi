# frozen_string_literal: true

require_relative "lib/seimi/version"

Gem::Specification.new do |spec|
  spec.name = "seimi"
  spec.version = Seimi::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "舎密の式を解剖し釣合はする絡繰に候"
  spec.description = "化学式の分子の量を秤り、反応式の割合の数を厳密に釣合はすRubyGemに候"
  spec.homepage = "https://github.com/ydah/seimi"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md"
  }

  spec.files = Dir["lib/**/*.rb"] +
               Dir["test/**/*.rb"] +
               ["exe/seimi", "Gemfile", "Rakefile", "README.md", "CHANGELOG.md", "LICENSE.txt"]
  spec.bindir = "exe"
  spec.executables = ["seimi"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
