#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

class HttpBenchmark
  def initialize(base_url = 'http://localhost:3000')
    @base_url = base_url
    @results = {
      ruby: [],
      rust: [],
      errors: []
    }
  end
  
  def run_benchmark(iterations = 10)
    puts "🚀 HTTP Benchmark - Rails Puma Server"
    puts "=" * 60
    puts "Base URL: #{@base_url}"
    puts "Iterations: #{iterations}"
    puts "Testing JSON humanization with ~200KB data"
    puts
    
    # Check server availability
    unless server_available?
      puts "❌ Server not available at #{@base_url}"
      puts "💡 Start the server with: bundle exec rails server"
      return
    end
    
    puts "✅ Server is running"
    puts
    
    # Warm up the server
    puts "🔥 Warming up server..."
    2.times do
      make_request('/search/ruby_humanize')
      make_request('/search/rust_humanize')
    end
    puts "✅ Warmup complete"
    puts
    
    # Run Ruby endpoint benchmark
    puts "🔴 Testing Ruby Implementation..."
    iterations.times do |i|
      print "  Request #{i + 1}/#{iterations}... "
      
      start_time = Time.now
      response = make_request('/search/ruby_humanize')
      total_time = ((Time.now - start_time) * 1000).round(2)
      
      if response && response['status'] == 'success'
        server_time = response['duration_ms']
        @results[:ruby] << {
          total_time: total_time,
          server_time: server_time,
          result_length: response['result_length']
        }
        puts "#{total_time}ms (server: #{server_time}ms)"
      else
        @results[:errors] << "Ruby request #{i + 1} failed"
        puts "FAILED"
      end
    end
    
    puts
    
    # Run Rust endpoint benchmark
    puts "🦀 Testing Rust Implementation..."
    iterations.times do |i|
      print "  Request #{i + 1}/#{iterations}... "
      
      start_time = Time.now
      response = make_request('/search/rust_humanize')
      total_time = ((Time.now - start_time) * 1000).round(2)
      
      if response && response['status'] == 'success'
        server_time = response['duration_ms']
        @results[:rust] << {
          total_time: total_time,
          server_time: server_time,
          result_length: response['result_length']
        }
        puts "#{total_time}ms (server: #{server_time}ms)"
      else
        @results[:errors] << "Rust request #{i + 1} failed"
        puts "FAILED"
      end
    end
    
    puts
    
    # Analyze results
    analyze_results
    
    # Test the built-in benchmark endpoint
    puts "\n🔬 Testing Built-in Benchmark Endpoint..."
    benchmark_response = make_request('/search/benchmark')
    if benchmark_response && benchmark_response['status'] == 'success'
      display_builtin_benchmark(benchmark_response['benchmark_results'])
    end
  end
  
  private
  
  def server_available?
    uri = URI("#{@base_url}/up")
    response = Net::HTTP.get_response(uri)
    response.code == '200'
  rescue
    false
  end
  
  def make_request(path)
    uri = URI("#{@base_url}#{path}")
    response = Net::HTTP.get_response(uri)
    
    if response.code == '200'
      JSON.parse(response.body)
    else
      puts "HTTP #{response.code}: #{response.body}"
      nil
    end
  rescue => e
    puts "Request error: #{e.message}"
    nil
  end
  
  def analyze_results
    return if @results[:ruby].empty? || @results[:rust].empty?
    
    puts "🏆 HTTP Benchmark Results"
    puts "=" * 60
    
    # Calculate statistics for total request time (including network)
    ruby_total_times = @results[:ruby].map { |r| r[:total_time] }
    rust_total_times = @results[:rust].map { |r| r[:total_time] }
    
    ruby_total_avg = ruby_total_times.sum / ruby_total_times.size
    rust_total_avg = rust_total_times.sum / rust_total_times.size
    
    # Calculate statistics for server processing time
    ruby_server_times = @results[:ruby].map { |r| r[:server_time] }
    rust_server_times = @results[:rust].map { |r| r[:server_time] }
    
    ruby_server_avg = ruby_server_times.sum / ruby_server_times.size
    rust_server_avg = rust_server_times.sum / rust_server_times.size
    
    puts "📊 Total Request Time (including network overhead):"
    puts "   Ruby:  #{ruby_total_avg.round(2)}ms avg (#{ruby_total_times.min}-#{ruby_total_times.max}ms)"
    puts "   Rust:  #{rust_total_avg.round(2)}ms avg (#{rust_total_times.min}-#{rust_total_times.max}ms)"
    
    if rust_total_avg < ruby_total_avg
      total_improvement = ((ruby_total_avg - rust_total_avg) / ruby_total_avg * 100).round(1)
      total_speedup = (ruby_total_avg / rust_total_avg).round(2)
      puts "   ✅ Rust is #{total_improvement}% faster (#{total_speedup}x speedup)"
    else
      puts "   ❌ Ruby is faster for total request time"
    end
    
    puts
    puts "⚡ Server Processing Time (pure computation):"
    puts "   Ruby:  #{ruby_server_avg.round(2)}ms avg (#{ruby_server_times.min}-#{ruby_server_times.max}ms)"
    puts "   Rust:  #{rust_server_avg.round(2)}ms avg (#{rust_server_times.min}-#{rust_server_times.max}ms)"
    
    if rust_server_avg < ruby_server_avg
      server_improvement = ((ruby_server_avg - rust_server_avg) / ruby_server_avg * 100).round(1)
      server_speedup = (ruby_server_avg / rust_server_avg).round(2)
      puts "   ✅ Rust is #{server_improvement}% faster (#{server_speedup}x speedup)"
      puts "   💾 Time saved: #{(ruby_server_avg - rust_server_avg).round(2)}ms per request"
    else
      puts "   ❌ Ruby is faster for server processing"
    end
    
    # Network overhead analysis
    ruby_network_overhead = ruby_total_avg - ruby_server_avg
    rust_network_overhead = rust_total_avg - rust_server_avg
    
    puts
    puts "🌐 Network Overhead Analysis:"
    puts "   Ruby network overhead:  #{ruby_network_overhead.round(2)}ms"
    puts "   Rust network overhead:  #{rust_network_overhead.round(2)}ms"
    puts "   Network consistency:    #{(ruby_network_overhead - rust_network_overhead).abs.round(2)}ms difference"
    
    # Throughput calculation
    puts
    puts "📈 Throughput Analysis (requests per second):"
    ruby_rps = (1000.0 / ruby_total_avg).round(1)
    rust_rps = (1000.0 / rust_total_avg).round(1)
    puts "   Ruby:  #{ruby_rps} req/sec"
    puts "   Rust:  #{rust_rps} req/sec"
    puts "   Improvement: +#{(rust_rps - ruby_rps).round(1)} req/sec"
    
    # Error analysis
    if @results[:errors].any?
      puts
      puts "❌ Errors encountered:"
      @results[:errors].each { |error| puts "   • #{error}" }
    end
    
    puts
    puts "🎯 Real-World Impact:"
    if rust_server_avg < ruby_server_avg
      time_saved = ruby_server_avg - rust_server_avg
      puts "   • #{time_saved.round(2)}ms faster per request"
      puts "   • #{(time_saved * 1000).round(0)}ms saved per 1,000 requests"
      puts "   • #{(time_saved * 86400).round(0)}ms saved per day (1 req/sec)"
      puts "   • Significant improvement for high-traffic APIs"
    end
  end
  
  def display_builtin_benchmark(results)
    puts "📊 Built-in Server Benchmark Results:"
    puts "   Ruby:  #{results['ruby']['average_ms']}ms avg"
    puts "   Rust:  #{results['rust']['average_ms']}ms avg"
    puts "   Speedup: #{results['comparison']['speedup']}x"
    puts "   Improvement: #{results['comparison']['improvement_percent']}%"
    puts "   Data size: #{results['data_size_kb']} KB"
  end
end

# Command line interface
if __FILE__ == $0
  base_url = ARGV[0] || 'http://localhost:3000'
  iterations = (ARGV[1] || 10).to_i
  
  benchmark = HttpBenchmark.new(base_url)
  benchmark.run_benchmark(iterations)
end