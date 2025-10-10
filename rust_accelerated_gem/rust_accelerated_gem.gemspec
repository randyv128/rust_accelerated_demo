# frozen_string_literal: true

require_relative "lib/rust_accelerated_gem/version"

Gem::Specification.new do |spec|
  spec.name = "rust_accelerated_gem"
  spec.version = RustAcceleratedGem::VERSION
  spec.authors = ["mrpandapants"]
  spec.email = ["villanuevarandy237@gmail.com"]

  spec.summary = "A hybrid Ruby/Rust gem for performance-critical operations"
  spec.description = "Provides Rust-accelerated OpenSearch operations with Ruby interface for improved performance"
  spec.homepage = "https://github.com/example/rust_accelerated_gem"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.6.0"
  spec.required_rubygems_version = ">= 3.3.11"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/example/rust_accelerated_gem"
  spec.metadata["changelog_uri"] = "https://github.com/example/rust_accelerated_gem/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) || f.start_with?(*%w[bin/ test/ spec/ features/ .git .circleci appveyor])
    end
  end
  
  # Platform-specific configurations
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  
  # Support multiple platforms
  if RUBY_PLATFORM =~ /darwin/
    spec.platform = Gem::Platform.new(['universal', 'darwin'])
  elsif RUBY_PLATFORM =~ /linux.*aarch64/
    spec.platform = Gem::Platform.new(['aarch64', 'linux'])
  elsif RUBY_PLATFORM =~ /linux/
    spec.platform = Gem::Platform.new(['x86_64', 'linux'])
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
  spec.extensions = ["ext/rust_accelerated_gem/extconf.rb"]

  # Post-install message and build hook
  spec.post_install_message = "Building Rust extension for rust_accelerated_gem..."

  # Runtime dependencies
  spec.add_dependency "rb_sys", "~> 0.9"
  
  # Development dependencies
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "standard", "~> 1.3"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
