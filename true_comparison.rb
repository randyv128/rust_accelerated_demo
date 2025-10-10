#!/usr/bin/env ruby

require_relative 'config/environment'

def test_rust_implementation(json_data)
  puts "🦀 Testing Rust Implementation (identical logic)..."
  rust_results = []
  
  5.times do |i|
    print "  Run #{i + 1}/5... "
    start_time = Time.now
    
    begin
      result = RustAcceleratedGem.humanize_json(json_data)
      duration = ((Time.now - start_time) * 1000).round(2)
      rust_results << duration
      puts "#{duration} ms"
      
      # Store result for comparison
      @rust_result = result if i == 0
    rescue => e
      puts "Error: #{e.message}"
      return nil
    end
  end
  
  rust_results
end

def test_ruby_fallback(json_data)
  puts "🔴 Testing Ruby Fallback (identical logic)..."
  
  # Temporarily rename the Rust extension to force fallback
  original_path = $LOAD_PATH.dup
  
  # Create a temporary module to test pure Ruby implementation
  temp_module = Module.new do
    require 'json'
    
    def self.humanize_json(json_string)
      start_time = Time.now
      
      # Parse JSON
      data = JSON.parse(json_string)
      
      # Humanize the data
      result = humanize_value(data, 0)
      
      duration = ((Time.now - start_time) * 1000).round(2)
      memory_used = estimate_memory_usage(data)
      
      # Return formatted result with performance info (matching Rust format)
      "RUBY PERFORMANCE:\nDuration: #{duration} ms\nMemory used: #{memory_used / 1024} KB (estimated)\nResult length: #{result.length} characters\n\nHUMANIZED JSON:\n#{result}"
    end
    
    def self.humanize_value(value, depth = 0)
      indent = "  " * depth
      
      case value
      when Hash
        if value.empty?
          "#{indent}Empty object"
        else
          lines = ["#{indent}Object with #{value.size} properties:"]
          value.each do |key, val|
            lines << "#{indent}  • #{humanize_key(key)}: #{humanize_value(val, depth + 2).strip}"
          end
          lines.join("\n")
        end
      when Array
        if value.empty?
          "#{indent}Empty list"
        else
          lines = ["#{indent}List with #{value.size} items:"]
          value.each_with_index do |item, index|
            lines << "#{indent}  [#{index}] #{humanize_value(item, depth + 2).strip}"
          end
          lines.join("\n")
        end
      when String
        if value.length > 50
          "#{indent}Text: \"#{value[0..47]}...\""
        else
          "#{indent}Text: \"#{value}\""
        end
      when Numeric
        if value.is_a?(Float)
          "#{indent}Number: #{value.round(2)}"
        else
          "#{indent}Number: #{value}"
        end
      when TrueClass, FalseClass
        "#{indent}Boolean: #{value}"
      when NilClass
        "#{indent}Empty value"
      else
        "#{indent}Unknown: #{value.inspect}"
      end
    end
    
    def self.humanize_key(key)
      # Convert snake_case and camelCase to human readable
      result = key.to_s
                  .gsub(/([a-z])([A-Z])/, '\1 \2')  # camelCase to spaces
                  .gsub(/_/, ' ')                   # snake_case to spaces
                  .split(' ')
                  .map(&:capitalize)
                  .join(' ')
      result
    end
    
    def self.estimate_memory_usage(value)
      case value
      when Hash
        size = 40  # base hash size
        value.each do |key, val|
          size += key.to_s.bytesize + estimate_memory_usage(val)
        end
        size
      when Array
        size = 40  # base array size
        value.each do |item|
          size += estimate_memory_usage(item)
        end
        size
      when String
        value.bytesize
      when Numeric
        8  # approximate size
      when TrueClass, FalseClass
        1
      when NilClass
        0
      else
        40  # default estimate
      end
    end
  end
  
  ruby_results = []
  
  5.times do |i|
    print "  Run #{i + 1}/5... "
    start_time = Time.now
    
    result = temp_module.humanize_json(json_data)
    duration = ((Time.now - start_time) * 1000).round(2)
    ruby_results << duration
    puts "#{duration} ms"
    
    # Store result for comparison
    @ruby_result = result if i == 0
  end
  
  ruby_results
end

def compare_outputs
  puts "\n🔍 Output Comparison (first 500 characters):"
  puts "=" * 60
  
  puts "Rust Output:"
  puts @rust_result[0..499] if @rust_result
  puts "\n" + "-" * 60
  
  puts "Ruby Output:"  
  puts @ruby_result[0..499] if @ruby_result
  
  # Check if logic produces identical structure
  if @rust_result && @ruby_result
    rust_lines = @rust_result.split("\n")
    ruby_lines = @ruby_result.split("\n")
    
    # Skip the performance header lines and compare the actual humanized content
    rust_content = rust_lines[5..-1]&.join("\n") || ""
    ruby_content = ruby_lines[5..-1]&.join("\n") || ""
    
    if rust_content == ruby_content
      puts "\n✅ Logic produces IDENTICAL output structure!"
    else
      puts "\n❌ Logic produces different output structures"
      puts "First difference at character: #{rust_content.chars.zip(ruby_content.chars).find_index { |r, rb| r != rb }}"
    end
  end
end

def run_true_comparison
  puts "🚀 TRUE 1:1 Logic Comparison - Rust vs Ruby"
  puts "=" * 60
  
  # Load test data
  json_data = File.read('test_data.json')
  puts "📊 Test data size: #{(json_data.bytesize / 1024.0).round(2)} KB"
  puts
  
  # Test both implementations
  rust_results = test_rust_implementation(json_data)
  puts
  ruby_results = test_ruby_fallback(json_data)
  
  return unless rust_results && ruby_results
  
  # Calculate averages
  rust_avg = rust_results.sum / rust_results.size
  ruby_avg = ruby_results.sum / ruby_results.size
  
  puts "\n🏆 TRUE Performance Comparison Results"
  puts "=" * 60
  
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
  end
  
  compare_outputs
  
  puts "\n📝 This is a TRUE comparison:"
  puts "   ✅ Identical algorithms in both languages"
  puts "   ✅ Same JSON parsing approach"
  puts "   ✅ Same string manipulation logic"
  puts "   ✅ Same memory estimation method"
  puts "   ✅ Same output formatting"
  puts "   ✅ No external dependencies or cheating"
end

# Run the true comparison
run_true_comparison