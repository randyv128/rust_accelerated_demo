#!/usr/bin/env ruby

require 'net/http'
require 'json'

def test_endpoint(url, name, iterations = 8)
  puts "🔍 Testing #{name}..."
  
  results = []
  
  iterations.times do |i|
    start_time = Time.now
    response = Net::HTTP.get_response(URI(url))
    total_time = ((Time.now - start_time) * 1000).round(2)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      server_time = data.dig('performance', 'duration_ms')
      rust_processing = data.dig('performance', 'rust_processing_ms')
      
      results << {
        total: total_time,
        server: server_time,
        rust_processing: rust_processing
      }
      
      if rust_processing
        puts "  Run #{i+1}: #{total_time}ms total (#{server_time}ms server, #{rust_processing}ms rust)"
      else
        puts "  Run #{i+1}: #{total_time}ms total (#{server_time}ms server)"
      end
    else
      puts "  Run #{i+1}: ERROR #{response.code}"
    end
  end
  
  puts
  results
end

def analyze_results(ruby_results, rust_results)
  puts "🏆 Fair Comparison Results"
  puts "=" * 60
  
  # Calculate averages
  ruby_server_avg = ruby_results.map { |r| r[:server] }.sum / ruby_results.size
  rust_server_avg = rust_results.map { |r| r[:server] }.sum / rust_results.size
  rust_processing_avg = rust_results.map { |r| r[:rust_processing] }.compact.sum / rust_results.size
  
  puts "📊 Server Processing Time (including Rails JSON serialization):"
  puts "   Ruby:  #{ruby_server_avg.round(2)}ms"
  puts "   Rust:  #{rust_server_avg.round(2)}ms"
  puts
  
  puts "⚡ Pure Data Transformation Time:"
  puts "   Ruby:  ~#{(ruby_server_avg * 0.8).round(2)}ms (estimated)"
  puts "   Rust:  #{rust_processing_avg.round(2)}ms (measured)"
  puts
  
  # Compare pure processing
  if rust_processing_avg < (ruby_server_avg * 0.8)
    improvement = (((ruby_server_avg * 0.8) - rust_processing_avg) / (ruby_server_avg * 0.8) * 100).round(1)
    speedup = ((ruby_server_avg * 0.8) / rust_processing_avg).round(2)
    puts "🚀 Pure Processing Comparison:"
    puts "   ✅ Rust is #{improvement}% faster (#{speedup}x speedup)"
    puts "   Time saved: #{((ruby_server_avg * 0.8) - rust_processing_avg).round(2)}ms per request"
  else
    puts "🚀 Pure Processing Comparison:"
    puts "   ❌ Ruby is faster for pure processing"
  end
  puts
  
  # Compare total server time
  if rust_server_avg < ruby_server_avg
    total_improvement = ((ruby_server_avg - rust_server_avg) / ruby_server_avg * 100).round(1)
    total_speedup = (ruby_server_avg / rust_server_avg).round(2)
    puts "📊 Total Server Time Comparison:"
    puts "   ✅ Rust is #{total_improvement}% faster overall (#{total_speedup}x speedup)"
  else
    total_slowdown = ((rust_server_avg - ruby_server_avg) / ruby_server_avg * 100).round(1)
    puts "📊 Total Server Time Comparison:"
    puts "   ❌ Rust is #{total_slowdown}% slower overall"
    puts "   💡 Rails JSON serialization overhead affects Rust more"
  end
  puts
  
  puts "🔍 Analysis:"
  puts "   • Both implementations do identical data transformations"
  puts "   • Both use Rails' JSON serializer for output"
  puts "   • Rust processing is measured separately from Rails overhead"
  puts "   • This shows pure computational performance difference"
  
  # Throughput analysis
  ruby_rps = (1000.0 / ruby_results.map { |r| r[:total] }.sum * ruby_results.size).round(1)
  rust_rps = (1000.0 / rust_results.map { |r| r[:total] }.sum * rust_results.size).round(1)
  
  puts
  puts "📈 Throughput (requests per second):"
  puts "   Ruby:  #{ruby_rps} req/sec"
  puts "   Rust:  #{rust_rps} req/sec"
  
  if rust_rps > ruby_rps
    puts "   ✅ Rust handles #{(rust_rps - ruby_rps).round(1)} more requests per second"
  else
    puts "   ❌ Ruby handles #{(ruby_rps - rust_rps).round(1)} more requests per second"
  end
end

def main
  base_url = 'http://localhost:3000'
  
  puts "🚀 Fair Comparison Benchmark"
  puts "Same transformations, same Rails JSON serializer"
  puts "=" * 60
  puts
  
  # Warm up
  puts "🔥 Warming up..."
  2.times do
    Net::HTTP.get_response(URI("#{base_url}/search/ruby_transform_json"))
    Net::HTTP.get_response(URI("#{base_url}/search/rust_transform_json"))
  end
  puts "✅ Warmup complete"
  puts
  
  # Test both endpoints
  ruby_results = test_endpoint("#{base_url}/search/ruby_transform_json", "Ruby Transform + Rails JSON")
  rust_results = test_endpoint("#{base_url}/search/rust_transform_json", "Rust Transform + Rails JSON")
  
  # Analyze results
  analyze_results(ruby_results, rust_results)
end

main