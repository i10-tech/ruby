# frozen_string_literal: true

require_relative "lib/i10/version"

Gem::Specification.new do |spec|
  spec.name          = "i10"
  spec.version       = I10::VERSION
  spec.summary       = "The Ruby and Rails SDK for i10"
  spec.homepage      = "https://docs.i10.tech"
  spec.license       = "MIT"

  spec.author        = "i10"

  spec.metadata["homepage_uri"] = "https://i10.tech"
  spec.metadata["documentation_uri"] = "https://docs.i10.tech"
  spec.metadata["source_code_uri"] = "https://github.com/i10-tech/ruby"
  spec.metadata["bug_tracker_uri"] = "https://github.com/i10-tech/ruby/issues"

  spec.files         = Dir["LICENSE", "*.{md,txt}", "{app,lib}/**/*"]
  spec.require_path  = "lib"
  spec.required_ruby_version = ">= 3.2"
  spec.add_dependency "base64"
  spec.add_dependency "httparty", ">= 0.22.0"
end
