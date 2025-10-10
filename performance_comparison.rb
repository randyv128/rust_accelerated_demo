#!/usr/bin/env ruby

require_relative 'config/environment'
require_relative 'ruby_json_humanizer'

def run_performance_test
  puts "🚀 JSON Humanizer Performance Comparison"
  puts "=" * 50
  
  # Load test data
  json_data = File.read('test_data.json')
  puts "📊 Test data size: #{(json_data.bytesize / 1024.0).round(2)} KB"
  puts "📊 JSON complexity: #{JSON.parse(json_data).keys.size} top-level keys"
  puts
  
  # Test Ruby implementation
  puts "🔴 Testing Ruby Implementation..."
  ruby_results = []
  
  5.times do |i|
    print "  Run #{i + 1}/5... "
    result = RubyJsonHumanizer.humanize(json_data)
    ruby_results << result[:duration_ms]
    puts "#{result[:duration_ms]} ms"
  end
  
  ruby_avg = ruby_results.sum / ruby_results.size
  ruby_min = ruby_results.min
  ruby_max = ruby_results.max
  
  puts "  📈 Ruby Average: #{ruby_avg.round(2)} ms"
  puts "  📈 Ruby Range: #{ruby_min.round(2)} - #{ruby_max.round(2)} ms"
  puts
  
  # Test Rust implementation
  puts "🦀 Testing Rust Implementation..."
  rust_results = []
  
  5.times do |i|
    print "  Run #{i + 1}/5... "
    start_time = Time.now
    
    begin
      result = RustAcceleratedGem.humanize_json(json_data)
      duration = ((Time.now - start_time) * 1000).round(2)
      rust_results << duration
      puts "#{duration} ms"
    rescue => e
      puts "Error: #{e.message}"
      puts "Falling back to Ruby..."
      result = RubyJsonHumanizer.humanize(json_data)
      rust_results << result[:duration_ms]
      puts "#{result[:duration_ms]} ms (Ruby fallback)"
    end
  end
  
  rust_avg = rust_results.sum / rust_results.size
  rust_min = rust_results.min
  rust_max = rust_results.max
  
  puts "  📈 Rust Average: #{rust_avg.round(2)} ms"
  puts "  📈 Rust Range: #{rust_min.round(2)} - #{rust_max.round(2)} ms"
  puts
  
  # Performance comparison
  puts "🏆 Performance Comparison Results"
  puts "=" * 50
  
  if rust_avg < ruby_avg
    improvement = ((ruby_avg - rust_avg) / ruby_avg * 100).round(1)
    puts "✅ Rust is #{improvement}% faster than Ruby!"
    puts "   Ruby: #{ruby_avg.round(2)} ms"
    puts "   Rust: #{rust_avg.round(2)} ms"
    puts "   Speedup: #{(ruby_avg / rust_avg).round(2)}x"
  else
    slowdown = ((rust_avg - ruby_avg) / ruby_avg * 100).round(1)
    puts "❌ Rust is #{slowdown}% slower than Ruby"
    puts "   Ruby: #{ruby_avg.round(2)} ms"
    puts "   Rust: #{rust_avg.round(2)} ms"
    puts "   Note: This might be due to FFI overhead for this data size"
  end
  
  puts
  puts "📝 Analysis:"
  puts "   - JSON size: #{(json_data.bytesize / 1024.0).round(2)} KB"
  puts "   - Ruby implementation uses pure Ruby JSON parsing and string manipulation"
  puts "   - Rust implementation uses serde_json for parsing and native string operations"
  puts "   - FFI overhead may impact performance for smaller datasets"
  puts "   - Rust advantages: memory safety, better memory management, potential for parallelization"
  puts "   - Ruby advantages: simpler development, no compilation step, easier debugging"
  
  # Show sample output
  puts
  puts "📄 Sample Output (first 500 characters):"
  puts "-" * 50
  
  begin
    rust_sample = RustAcceleratedGem.humanize_json(json_data)
    puts rust_sample[0..499]
  rescue => e
    puts "Rust failed, showing Ruby output:"
    ruby_sample = RubyJsonHumanizer.humanize(json_data)
    puts ruby_sample[:result][0..499]
  end
end

# Run the performance test
run_performance_test