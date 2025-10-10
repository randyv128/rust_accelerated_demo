#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

class JsonSerializationBenchmark
  def initialize(base_url = 'http://localhost:3000')
    @base_url = base_url
    @results = {
      ruby_text: [],
      rust_text: [],
      ruby_json: [],
      rust_json: [],
      errors: []
    }
  end
  
  def run_benchmark(iterations = 10)
    puts "🚀 JSON Serialization Benchmark - Rails Puma Server"
    puts "=" * 70
    puts "Base URL: #{@base_url}"
    puts "Iterations: #{iterations}"
    puts "Comparing text vs JSON serialization performance"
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
      make_request('/search/ruby_json_serialize')
      make_request('/search/rust_json_serialize')
    end
    puts "✅ Warmup complete"
    puts
    
    # Test all endpoints
    test_endpoint_performance('/search/ruby_humanize', 'Ruby Text Format', :ruby_text, iterations)
    test_endpoint_performance('/search/rust_humanize', 'Rust Text Format', :rust_text, iterations)
    test_endpoint_performance('/search/ruby_json_serialize', 'Ruby JSON Serialize', :ruby_json, iterations)
    test_endpoint_performance('/search/rust_json_serialize', 'Rust JSON Serialize', :rust_json, iterations)
    
    # Analyze results
    analyze_results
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
  
  def test_endpoint_performance(path, name, result_key, iterations)
    puts "🔍 Testing #{name}..."
    
    iterations.times do |i|
      print "  Request #{i + 1}/#{iterations}... "
      
      start_time = Time.now
      response = make_request(path)
      total_time = ((Time.now - start_time) * 1000).round(2)
      
      if response && (response['status'] == 'success' || response['performance'])
        server_time = response['duration_ms'] || response.dig('performance', 'duration_ms')
        result_length = response['result_length'] || estimate_json_size(response)
        
        @results[result_key] << {
          total_time: total_time,
          server_time: server_time,
          result_length: result_length
        }
        puts "#{total_time}ms (server: #{server_time}ms)"
      else
        @results[:errors] << "#{name} request #{i + 1} failed"
        puts "FAILED"
      end
    end
    
    puts
  end
  
  def estimate_json_size(response)
    response.to_json.length
  end
  
  def analyze_results
    return if @results.values.any?(&:empty?)
    
    puts "🏆 JSON Serialization Benchmark Results"
    puts "=" * 70
    
    # Calculate averages for each implementation
    ruby_text_avg = calculate_average(@results[:ruby_text], :server_time)
    rust_text_avg = calculate_average(@results[:rust_text], :server_time)
    ruby_json_avg = calculate_average(@results[:ruby_json], :server_time)
    rust_json_avg = calculate_average(@results[:rust_json], :server_time)
    
    puts "📊 Server Processing Time Comparison:"
    puts "   Ruby Text Format:     #{ruby_text_avg.round(2)}ms"
    puts "   Rust Text Format:     #{rust_text_avg.round(2)}ms"
    puts "   Ruby JSON Serialize:  #{ruby_json_avg.round(2)}ms"
    puts "   Rust JSON Serialize:  #{rust_json_avg.round(2)}ms"
    puts
    
    # Text format comparison
    if rust_text_avg < ruby_text_avg
      text_improvement = ((ruby_text_avg - rust_text_avg) / ruby_text_avg * 100).round(1)
      text_speedup = (ruby_text_avg / rust_text_avg).round(2)
      puts "📝 Text Format Performance:"
      puts "   ✅ Rust is #{text_improvement}% faster (#{text_speedup}x speedup)"
      puts "   Time saved: #{(ruby_text_avg - rust_text_avg).round(2)}ms per request"
    else
      puts "📝 Text Format Performance:"
      puts "   ❌ Ruby is faster for text format"
    end
    puts
    
    # JSON serialization comparison
    if rust_json_avg < ruby_json_avg
      json_improvement = ((ruby_json_avg - rust_json_avg) / ruby_json_avg * 100).round(1)
      json_speedup = (ruby_json_avg / rust_json_avg).round(2)
      puts "🔄 JSON Serialization Performance:"
      puts "   ✅ Rust is #{json_improvement}% faster (#{json_speedup}x speedup)"
      puts "   Time saved: #{(ruby_json_avg - rust_json_avg).round(2)}ms per request"
    else
      puts "🔄 JSON Serialization Performance:"
      puts "   ❌ Ruby is faster for JSON serialization"
    end
    puts
    
    # Cross-format comparison
    puts "🔀 Cross-Format Analysis:"
    puts "   Ruby: Text vs JSON difference: #{(ruby_json_avg - ruby_text_avg).round(2)}ms"
    puts "   Rust: Text vs JSON difference: #{(rust_json_avg - rust_text_avg).round(2)}ms"
    
    if (ruby_json_avg - ruby_text_avg) > (rust_json_avg - rust_text_avg)
      puts "   ✅ Rust has lower JSON serialization overhead"
    else
      puts "   ❌ Ruby has lower JSON serialization overhead"
    end
    puts
    
    # Overall winner
    fastest_time = [ruby_text_avg, rust_text_avg, ruby_json_avg, rust_json_avg].min
    case fastest_time
    when rust_json_avg
      puts "🏆 Overall Winner: Rust JSON Serialize (#{rust_json_avg.round(2)}ms)"
    when rust_text_avg
      puts "🏆 Overall Winner: Rust Text Format (#{rust_text_avg.round(2)}ms)"
    when ruby_json_avg
      puts "🏆 Overall Winner: Ruby JSON Serialize (#{ruby_json_avg.round(2)}ms)"
    when ruby_text_avg
      puts "🏆 Overall Winner: Ruby Text Format (#{ruby_text_avg.round(2)}ms)"
    end
    
    # Throughput analysis
    puts
    puts "📈 Throughput Analysis (requests per second):"
    ruby_text_rps = (1000.0 / calculate_average(@results[:ruby_text], :total_time)).round(1)
    rust_text_rps = (1000.0 / calculate_average(@results[:rust_text], :total_time)).round(1)
    ruby_json_rps = (1000.0 / calculate_average(@results[:ruby_json], :total_time)).round(1)
    rust_json_rps = (1000.0 / calculate_average(@results[:rust_json], :total_time)).round(1)
    
    puts "   Ruby Text:     #{ruby_text_rps} req/sec"
    puts "   Rust Text:     #{rust_text_rps} req/sec"
    puts "   Ruby JSON:     #{ruby_json_rps} req/sec"
    puts "   Rust JSON:     #{rust_json_rps} req/sec"
    
    # Error analysis
    if @results[:errors].any?
      puts
      puts "❌ Errors encountered:"
      @results[:errors].each { |error| puts "   • #{error}" }
    end
  end
  
  def calculate_average(results, key)
    return 0 if results.empty?
    results.map { |r| r[key] }.sum.to_f / results.size
  end
end

# Command line interface
if __FILE__ == $0
  base_url = ARGV[0] || 'http://localhost:3000'
  iterations = (ARGV[1] || 8).to_i
  
  benchmark = JsonSerializationBenchmark.new(base_url)
  benchmark.run_benchmark(iterations)
end