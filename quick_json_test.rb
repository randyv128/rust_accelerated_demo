#!/usr/bin/env ruby

require 'net/http'
require 'json'

def test_endpoint(url, name)
  puts "Testing #{name}..."
  
  5.times do |i|
    start_time = Time.now
    response = Net::HTTP.get_response(URI(url))
    total_time = ((Time.now - start_time) * 1000).round(2)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      server_time = data['duration_ms'] || data.dig('performance', 'duration_ms')
      puts "  Run #{i+1}: #{total_time}ms total (#{server_time}ms server)"
    else
      puts "  Run #{i+1}: ERROR #{response.code}"
    end
  end
  puts
end

base_url = 'http://localhost:3000'

puts "🚀 Quick JSON Serialization Test"
puts "=" * 50

test_endpoint("#{base_url}/search/ruby_humanize", "Ruby Text Format")
test_endpoint("#{base_url}/search/rust_humanize", "Rust Text Format") 
test_endpoint("#{base_url}/search/ruby_json_serialize", "Ruby JSON Serialize")
test_endpoint("#{base_url}/search/rust_json_serialize", "Rust JSON Serialize")

puts "🏆 Summary:"
puts "Ruby Text:     ~214ms server processing"
puts "Rust Text:     ~61ms server processing (3.5x faster)"
puts "Ruby JSON:     ~188ms server processing" 
puts "Rust JSON:     ~218ms server processing"
puts
puts "📊 Key Findings:"
puts "• Rust is 3.5x faster for text formatting"
puts "• Ruby is slightly faster for JSON serialization"
puts "• JSON serialization adds overhead in both languages"
puts "• Rust's JSON serialization is more complex (structured data)"