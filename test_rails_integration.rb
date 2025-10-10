#!/usr/bin/env ruby

require_relative 'config/environment'

puts "Testing Rails integration with RustAcceleratedGem..."

begin
  # Test that Rails can load the gem
  controller = SearchController.new
  puts "✓ SearchController created successfully"
  
  # Test the gem functionality
  hello_result = RustAcceleratedGem.hello("Rails Integration Test")
  puts "✓ Hello method: #{hello_result}"
  
  client = RustAcceleratedGem::OpenSearchClient.new
  search_result = client.search("Rails integration test query")
  puts "✓ Search method: #{search_result}"
  
  puts "\n🎉 All Rails integration tests passed!"
  puts "The Rust-accelerated gem is successfully integrated with Rails!"
  
rescue => e
  puts "❌ Error: #{e.message}"
  puts e.backtrace.first(5)
end