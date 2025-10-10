#!/usr/bin/env ruby

# Add the gem path to load path
$LOAD_PATH.unshift(File.expand_path('../rust_accelerated_gem/lib', __dir__))

begin
  require 'rust_accelerated_gem'
  
  puts "Testing RustAcceleratedGem..."
  
  # Test the hello method
  if RustAcceleratedGem.respond_to?(:hello)
    result = RustAcceleratedGem.hello("World")
    puts "Hello method result: #{result}"
  else
    puts "Hello method not available"
  end
  
  # Test OpenSearchClient
  client = RustAcceleratedGem::OpenSearchClient.new
  puts "OpenSearchClient created successfully"
  
  search_result = client.search("test query")
  puts "Search result: #{search_result}"
  
  puts "All tests passed!"
  
rescue LoadError => e
  puts "Failed to load gem: #{e.message}"
rescue => e
  puts "Error: #{e.message}"
  puts e.backtrace
end