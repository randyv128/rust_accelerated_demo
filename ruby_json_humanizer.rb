#!/usr/bin/env ruby

require 'json'

class RubyJsonHumanizer
  def self.humanize(json_string)
    start_time = Time.now
    
    # Parse JSON
    data = JSON.parse(json_string)
    
    # Humanize the data
    result = humanize_value(data, 0)
    
    end_time = Time.now
    duration = ((end_time - start_time) * 1000).round(2)
    
    {
      result: result,
      duration_ms: duration,
      memory_used: get_memory_usage
    }
  end
  
  private
  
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
    key.to_s
       .gsub(/([a-z])([A-Z])/, '\1 \2')  # camelCase to spaces
       .gsub(/_/, ' ')                   # snake_case to spaces
       .split(' ')
       .map(&:capitalize)
       .join(' ')
  end
  
  def self.get_memory_usage
    # Simple memory usage estimation (not perfect but gives an idea)
    GC.stat[:total_allocated_objects] * 40  # rough estimate in bytes
  end
end

# Test the Ruby implementation
if __FILE__ == $0
  puts "Testing Ruby JSON Humanizer..."
  
  json_data = File.read('test_data.json')
  puts "JSON size: #{json_data.bytesize / 1024.0} KB"
  
  result = RubyJsonHumanizer.humanize(json_data)
  
  puts "\nRuby Performance:"
  puts "Duration: #{result[:duration_ms]} ms"
  puts "Memory used: #{result[:memory_used] / 1024.0} KB (estimated)"
  puts "Result length: #{result[:result].length} characters"
  puts "\nFirst 500 characters of result:"
  puts result[:result][0..499]
end