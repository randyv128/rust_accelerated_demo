# frozen_string_literal: true

require_relative "rust_accelerated_gem/version"
require 'json'

begin
  require_relative "rust_accelerated_gem/rust_accelerated_gem"
rescue LoadError => e
  warn "Failed to load Rust extension: #{e.message}"
  warn "Run 'ruby script/build-local-gems' from the main project to build the extension"
  warn "Falling back to pure Ruby implementation"
  
  # Pure Ruby fallback implementation
  module RustAcceleratedGem
    def self.hello(subject)
      "Hello from Ruby fallback, #{subject}!"
    end
    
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
    
    private
    
    def self.humanize_value(value, depth = 0)
      indent = "  " * depth
      
      case value
      when Hash
        if value.empty?
          "#{indent}Empty object"
        else
          lines = ["#{indent}Object with #{value.size} properties:"]
          # Sort keys to ensure consistent order (matching Rust)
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
    
    class OpenSearchClient
      def initialize(config = {})
        @config = config
        puts "OpenSearchClient initialized (Ruby fallback)"
      end
      
      def search(query, options = {})
        "Search results from Ruby fallback: #{query}"
      end
    end
  end
end

module RustAcceleratedGem
  class Error < StandardError; end
  
  # Ensure classes are available even if Rust extension loads
  unless defined?(OpenSearchClient)
    class OpenSearchClient
      def initialize(config = {})
        @config = config
        puts "OpenSearchClient initialized (Ruby fallback)"
      end
      
      def search(query, options = {})
        "Search results from Ruby fallback: #{query}"
      end
    end
  end
end
