#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

def test_endpoint(url, name)
  puts "🔍 Testing #{name}..."
  
  start_time = Time.now
  uri = URI(url)
  response = Net::HTTP.get_response(uri)
  total_time = ((Time.now - start_time) * 1000).round(2)
  
  if response.code == '200'
    data = JSON.parse(response.body)
    puts "  ✅ Status: #{data['status']}"
    puts "  ⏱️  Total time: #{total_time}ms"
    puts "  🖥️  Server time: #{data['duration_ms']}ms" if data['duration_ms']
    puts "  📏 Result length: #{data['result_length']}" if data['result_length']
    puts "  📊 Data size: #{data['data_size_kb']}KB" if data['data_size_kb']
    puts
    return data
  else
    puts "  ❌ HTTP #{response.code}: #{response.body}"
    puts
    return nil
  end
rescue => e
  puts "  ❌ Error: #{e.message}"
  puts
  return nil
end

def main
  base_url = 'http://localhost:3000'
  
  puts "🚀 Testing Rails Endpoints"
  puts "=" * 40
  puts "Base URL: #{base_url}"
  puts
  
  # Test server health
  puts "🏥 Checking server health..."
  health = test_endpoint("#{base_url}/up", "Health Check")
  
  unless health
    puts "❌ Server not available. Start with: bundle exec rails server"
    return
  end
  
  # Test Ruby endpoint
  ruby_result = test_endpoint("#{base_url}/search/ruby_humanize", "Ruby Humanizer")
  
  # Test Rust endpoint  
  rust_result = test_endpoint("#{base_url}/search/rust_humanize", "Rust Humanizer")
  
  # Test benchmark endpoint
  benchmark_result = test_endpoint("#{base_url}/search/benchmark", "Built-in Benchmark")
  
  # Compare results
  if ruby_result && rust_result
    puts "🏆 Quick Comparison:"
    puts "  Ruby:  #{ruby_result['duration_ms']}ms"
    puts "  Rust:  #{rust_result['duration_ms']}ms"
    
    if rust_result['duration_ms'] < ruby_result['duration_ms']
      speedup = (ruby_result['duration_ms'] / rust_result['duration_ms']).round(2)
      improvement = ((ruby_result['duration_ms'] - rust_result['duration_ms']) / ruby_result['duration_ms'] * 100).round(1)
      puts "  ✅ Rust is #{improvement}% faster (#{speedup}x speedup)"
    else
      puts "  ❌ Ruby is faster"
    end
  end
  
  if benchmark_result && benchmark_result['benchmark_results']
    comp = benchmark_result['benchmark_results']['comparison']
    puts
    puts "📊 Built-in Benchmark Results:"
    puts "  Speedup: #{comp['speedup']}x"
    puts "  Improvement: #{comp['improvement_percent']}%"
    puts "  Time saved: #{comp['time_saved_ms']}ms per request"
  end
end

main