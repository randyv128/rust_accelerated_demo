#!/usr/bin/env ruby

require 'json'
require 'time'

def generate_nested_data(depth = 0, max_depth = 5)
  return "leaf_value_#{rand(1000)}" if depth >= max_depth
  
  case rand(3)
  when 0
    # Generate array
    (1..rand(3..8)).map { generate_nested_data(depth + 1, max_depth) }
  when 1
    # Generate hash
    hash = {}
    (1..rand(5..12)).each do |i|
      key = ["user_#{i}", "data_#{i}", "config_#{i}", "metadata_#{i}", "attributes_#{i}"].sample
      hash[key] = generate_nested_data(depth + 1, max_depth)
    end
    hash
  else
    # Generate primitive values
    case rand(4)
    when 0 then rand(1..10000)
    when 1 then rand * 1000
    when 2 then [true, false].sample
    else "string_value_#{rand(1000)}"
    end
  end
end

def generate_large_json
  puts "Generating large test JSON data..."
  
  data = {
    "version" => "1.0",
    "timestamp" => Time.now.iso8601,
    "metadata" => {
      "source" => "test_generator",
      "size_target" => "200kb",
      "complexity" => "high"
    },
    "users" => (1..50).map do |i|
      {
        "id" => i,
        "name" => "User #{i}",
        "email" => "user#{i}@example.com",
        "profile" => generate_nested_data(0, 4),
        "settings" => generate_nested_data(0, 3),
        "activity_log" => (1..rand(10..20)).map do |j|
          {
            "action" => ["login", "logout", "view", "edit", "delete"].sample,
            "timestamp" => (Time.now - rand(86400)).iso8601,
            "details" => generate_nested_data(0, 2)
          }
        end
      }
    end,
    "system_data" => generate_nested_data(0, 6),
    "analytics" => {
      "metrics" => (1..100).map do |i|
        {
          "metric_name" => "metric_#{i}",
          "value" => rand * 1000,
          "tags" => generate_nested_data(0, 2),
          "dimensions" => generate_nested_data(0, 3)
        }
      end
    }
  }
  
  json_string = JSON.pretty_generate(data)
  size_kb = json_string.bytesize / 1024.0
  
  puts "Generated JSON size: #{size_kb.round(2)} KB"
  
  File.write('test_data.json', json_string)
  puts "Saved to test_data.json"
  
  json_string
end

# Generate the test data
generate_large_json