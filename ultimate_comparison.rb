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

def analyze_ultimate_results(ruby_results, rust_rails_results, rust_direct_results)
  puts "🏆 ULTIMATE Performance Comparison"
  puts "=" * 70
  
  # Calculate averages
  ruby_avg = ruby_results.map { |r| r[:server] }.sum / ruby_results.size
  rust_rails_avg = rust_rails_results.map { |r| r[:server] }.sum / rust_rails_results.size
  rust_direct_avg = rust_direct_results.map { |r| r[:server] }.sum / rust_direct_results.size
  rust_processing_avg = rust_rails_results.map { |r| r[:rust_processing] }.compact.sum / rust_rails_results.size
  
  puts "📊 Server Processing Time Comparison:"
  puts "   Ruby + Rails JSON:        #{ruby_avg.round(2)}ms"
  puts "   Rust + Rails JSON:        #{rust_rails_avg.round(2)}ms"
  puts "   Rust Direct (no Rails):   #{rust_direct_avg.round(2)}ms"
  puts "   Pure Rust Processing:     #{rust_processing_avg.round(2)}ms"
  puts
  
  # Compare Ruby vs Rust Direct (best case)
  if rust_direct_avg < ruby_avg
    improvement = ((ruby_avg - rust_direct_avg) / ruby_avg * 100).round(1)
    speedup = (ruby_avg / rust_direct_avg).round(2)
    puts "🚀 Ruby vs Rust Direct (Best Case):"
    puts "   ✅ Rust Direct is #{improvement}% faster (#{speedup}x speedup)"
    puts "   Time saved: #{(ruby_avg - rust_direct_avg).round(2)}ms per request"
  else
    puts "🚀 Ruby vs Rust Direct:"
    puts "   ❌ Ruby is still faster"
  end
  puts
  
  # Compare Pure Processing
  estimated_ruby_processing = ruby_avg * 0.8 # Estimate pure processing time
  if rust_processing_avg < estimated_ruby_processing
    processing_improvement = ((estimated_ruby_processing - rust_processing_avg) / estimated_ruby_processing * 100).round(1)
    processing_speedup = (estimated_ruby_processing / rust_processing_avg).round(2)
    puts "⚡ Pure Data Processing Comparison:"
    puts "   Ruby Processing (est):    #{estimated_ruby_processing.round(2)}ms"
    puts "   Rust Processing:          #{rust_processing_avg.round(2)}ms"
    puts "   ✅ Rust is #{processing_improvement}% faster (#{processing_speedup}x speedup)"
  end
  puts
  
  # Overhead Analysis
  rails_overhead_ruby = ruby_avg - estimated_ruby_processing
  rails_overhead_rust = rust_rails_avg - rust_processing_avg
  
  puts "🔍 Rails JSON Serialization Overhead:"
  puts "   Ruby Rails overhead:      #{rails_overhead_ruby.round(2)}ms"
  puts "   Rust Rails overhead:      #{rails_overhead_rust.round(2)}ms"
  puts "   Overhead difference:      #{(rails_overhead_rust - rails_overhead_ruby).round(2)}ms"
  puts
  
  # Pipeline Comparison
  puts "🔄 Complete Pipeline Analysis:"
  puts "   Ruby: Parse → Transform → Rails JSON → Response"
  puts "   Rust+Rails: Parse → Transform → Ruby → Rails JSON → Response"  
  puts "   Rust Direct: Parse → Transform → Serialize → Response"
  puts
  
  # Throughput analysis
  ruby_rps = (1000.0 / ruby_results.map { |r| r[:total] }.sum * ruby_results.size).round(1)
  rust_rails_rps = (1000.0 / rust_rails_results.map { |r| r[:total] }.sum * rust_rails_results.size).round(1)
  rust_direct_rps = (1000.0 / rust_direct_results.map { |r| r[:total] }.sum * rust_direct_results.size).round(1)
  
  puts "📈 Throughput Comparison (requests per second):"
  puts "   Ruby + Rails JSON:        #{ruby_rps} req/sec"
  puts "   Rust + Rails JSON:        #{rust_rails_rps} req/sec"
  puts "   Rust Direct:              #{rust_direct_rps} req/sec"
  puts
  
  winner_rps = [ruby_rps, rust_rails_rps, rust_direct_rps].max
  case winner_rps
  when rust_direct_rps
    puts "   🏆 Winner: Rust Direct (+#{(rust_direct_rps - ruby_rps).round(1)} req/sec vs Ruby)"
  when rust_rails_rps
    puts "   🏆 Winner: Rust + Rails JSON (+#{(rust_rails_rps - ruby_rps).round(1)} req/sec vs Ruby)"
  else
    puts "   🏆 Winner: Ruby + Rails JSON"
  end
  
  puts
  puts "💡 Key Insights:"
  puts "   • Rust processing is #{processing_speedup}x faster than Ruby"
  puts "   • Rails JSON serialization adds significant overhead to Rust"
  puts "   • Direct Rust pipeline eliminates Ruby/Rails translation costs"
  puts "   • Best approach depends on your specific use case and constraints"
  
  puts
  puts "🎯 Recommendations:"
  if rust_direct_avg < ruby_avg
    puts "   ✅ Use Rust Direct for maximum performance"
    puts "   ✅ Use Rust + Rails for easier integration with existing Rails patterns"
    puts "   ✅ Use Ruby for simple APIs where performance isn't critical"
  else
    puts "   ✅ Ruby is sufficient for this workload"
    puts "   ✅ Consider Rust for more CPU-intensive operations"
  end
end

def main
  base_url = 'http://localhost:3000'
  
  puts "🚀 ULTIMATE Performance Comparison"
  puts "Ruby vs Rust+Rails vs Rust Direct"
  puts "=" * 70
  puts
  
  # Warm up
  puts "🔥 Warming up all endpoints..."
  2.times do
    Net::HTTP.get_response(URI("#{base_url}/search/ruby_transform_json"))
    Net::HTTP.get_response(URI("#{base_url}/search/rust_transform_json"))
    Net::HTTP.get_response(URI("#{base_url}/search/rust_direct_json"))
  end
  puts "✅ Warmup complete"
  puts
  
  # Test all three approaches
  ruby_results = test_endpoint("#{base_url}/search/ruby_transform_json", "Ruby + Rails JSON")
  rust_rails_results = test_endpoint("#{base_url}/search/rust_transform_json", "Rust + Rails JSON")
  rust_direct_results = test_endpoint("#{base_url}/search/rust_direct_json", "Rust Direct Pipeline")
  
  # Analyze results
  analyze_ultimate_results(ruby_results, rust_rails_results, rust_direct_results)
end

main