#!/usr/bin/env ruby

require_relative 'config/environment'

# Create a small, controlled test case
test_json = {
  "version" => "1.0",
  "user" => {
    "name" => "John",
    "age" => 30,
    "active" => true
  },
  "items" => [1, 2, "test"]
}.to_json

puts "🔍 Debug Comparison with Small Dataset"
puts "=" * 50
puts "Test JSON: #{test_json}"
puts

# Test Rust
puts "🦀 Rust Result:"
rust_result = RustAcceleratedGem.humanize_json(test_json)
puts rust_result
puts

# Test Ruby fallback by creating a temporary implementation
module TempRuby
  require 'json'
  
  def self.humanize_json(json_string)
    start_time = Time.now
    data = JSON.parse(json_string)
    result = humanize_value(data, 0)
    duration = ((Time.now - start_time) * 1000).round(2)
    memory_used = estimate_memory_usage(data)
    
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
        # Sort keys to ensure consistent order
        value.sort.each do |key, val|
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
    result = key.to_s
                .gsub(/([a-z])([A-Z])/, '\1 \2')
                .gsub(/_/, ' ')
                .split(' ')
                .map(&:capitalize)
                .join(' ')
    result
  end
  
  def self.estimate_memory_usage(value)
    case value
    when Hash
      size = 40
      value.each do |key, val|
        size += key.to_s.bytesize + estimate_memory_usage(val)
      end
      size
    when Array
      size = 40
      value.each do |item|
        size += estimate_memory_usage(item)
      end
      size
    when String
      value.bytesize
    when Numeric
      8
    when TrueClass, FalseClass
      1
    when NilClass
      0
    else
      40
    end
  end
end

puts "🔴 Ruby Result:"
ruby_result = TempRuby.humanize_json(test_json)
puts ruby_result