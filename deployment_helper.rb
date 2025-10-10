#!/usr/bin/env ruby

# Deployment helper to check platform compatibility

def check_platform_compatibility
  puts "🔍 Platform Compatibility Check"
  puts "=" * 40
  
  current_platform = Gem::Platform.local
  puts "Current platform: #{current_platform}"
  puts "Ruby platform: #{RUBY_PLATFORM}"
  puts "Architecture: #{RbConfig::CONFIG['target_cpu']}"
  puts "OS: #{RbConfig::CONFIG['target_os']}"
  
  # Check if we're on Graviton
  if RUBY_PLATFORM =~ /aarch64.*linux/
    puts "✅ Running on ARM64 Linux (likely Graviton)"
    
    # Check if Rust gem is available
    begin
      require 'rust_accelerated_gem'
      result = RustAcceleratedGem.hello("Graviton")
      
      if result.include?("Rust")
        puts "✅ Rust extension loaded successfully!"
        puts "🚀 Performance optimization active"
      else
        puts "⚠️  Using Ruby fallback"
        puts "💡 Consider rebuilding gem for this platform"
      end
      
    rescue LoadError => e
      puts "❌ Gem not available: #{e.message}"
      puts "💡 Need to install/rebuild gem for ARM64 Linux"
    end
    
  elsif RUBY_PLATFORM =~ /darwin.*arm64/
    puts "⚠️  Running on macOS ARM (development)"
    puts "💡 Remember to build for linux-arm64 before deploying"
    
  else
    puts "ℹ️  Running on: #{RUBY_PLATFORM}"
  end
  
  puts
  puts "📋 Deployment Recommendations:"
  
  if RUBY_PLATFORM =~ /aarch64.*linux/
    puts "  • You're on the target platform - gem should work directly"
    puts "  • If using Docker, ensure --platform=linux/arm64"
  else
    puts "  • Use Docker with --platform=linux/arm64 for building"
    puts "  • Or cross-compile with: cargo build --target aarch64-unknown-linux-gnu"
    puts "  • Consider CI/CD pipeline for automated builds"
  end
end

def show_deployment_options
  puts "\n🛠️  Deployment Options for Graviton:"
  puts "=" * 40
  
  puts "1. 🐳 Docker (Recommended):"
  puts "   docker build --platform=linux/arm64 -t myapp ."
  puts "   # Builds everything in correct environment"
  puts
  
  puts "2. 📦 Pre-built Gem:"
  puts "   # Build on Graviton instance or CI"
  puts "   bundle install && bundle exec rake compile"
  puts
  
  puts "3. 🔄 Cross-compilation:"
  puts "   # From macOS, cross-compile for Linux"
  puts "   rustup target add aarch64-unknown-linux-gnu"
  puts "   # Then rebuild gem with Linux target"
  puts
  
  puts "4. ☁️  CI/CD Pipeline:"
  puts "   # GitHub Actions with multiple runners"
  puts "   # Builds gems for all target platforms"
end

# Run the checks
check_platform_compatibility
show_deployment_options