#!/usr/bin/env ruby

require_relative 'config/environment'

puts "🔍 Testing new JSON serialization methods..."

# Test data
test_json = {
  "user" => {
    "name" => "John",
    "age" => 30
  },
  "items" => [1, 2, "test"]
}.to_json

puts "Test JSON: #{test_json}"
puts

# Test Rust structured method
begin
  puts "🦀 Testing Rust structured method..."
  result = RustAcceleratedGem.humanize_json_structured(test_json)
  puts "Result: #{result[0..200]}..."
  
  parsed = JSON.parse(result)
  puts "✅ Rust method works and returns valid JSON"
  puts "Performance: #{parsed['performance']}"
rescue => e
  puts "❌ Rust method failed: #{e.message}"
  puts e.backtrace.first(3)
end

puts

# Test Ruby structured method
begin
  puts "🔴 Testing Ruby structured method..."
  controller = SearchController.new
  data = JSON.parse(test_json)
  result = controller.send(:humanize_value_ruby_structured, data)
  puts "Result type: #{result.class}"
  puts "Result keys: #{result.keys}" if result.respond_to?(:keys)
  puts "✅ Ruby method works"
rescue => e
  puts "❌ Ruby method failed: #{e.message}"
  puts e.backtrace.first(3)
end