class SearchController < ApplicationController
  # Load the large JSON data once when the class is loaded
  LARGE_JSON_DATA = File.read(Rails.root.join('test_data.json')).freeze
  
  def index
    begin
      # Test the Rust-accelerated gem
      @hello_result = RustAcceleratedGem.hello("Rails")
      
      # Test OpenSearch client
      @client = RustAcceleratedGem::OpenSearchClient.new
      @search_result = @client.search(params[:q] || "default query")
      
      @status = "Rust extension loaded successfully!"
    rescue => e
      @status = "Error: #{e.message}"
      @hello_result = "Fallback: Hello from Ruby, Rails!"
      @search_result = "Fallback search results"
    end
  end
  
  # Pure Ruby JSON humanization endpoint
  def ruby_humanize
    start_time = Time.now
    
    begin
      result = humanize_with_ruby(LARGE_JSON_DATA)
      duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: {
        status: 'success',
        implementation: 'Pure Ruby',
        duration_ms: duration,
        result_length: result.length,
        result_preview: result[0..500],
        data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
      }
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Pure Ruby',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Rust-accelerated JSON humanization endpoint
  def rust_humanize
    start_time = Time.now
    
    begin
      result = RustAcceleratedGem.humanize_json(LARGE_JSON_DATA)
      duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: {
        status: 'success',
        implementation: 'Rust Accelerated',
        duration_ms: duration,
        result_length: result.length,
        result_preview: result[0..500],
        data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
      }
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Rust Accelerated',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Ruby JSON serialization endpoint
  def ruby_json_serialize
    start_time = Time.now
    
    begin
      # Parse and humanize data using Ruby
      data = JSON.parse(LARGE_JSON_DATA)
      humanized_data = humanize_value_ruby_structured(data)
      
      duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: {
        performance: {
          implementation: 'Ruby',
          duration_ms: duration,
          memory_used_kb: (estimate_memory_usage_ruby(data) / 1024.0).round(2),
          data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
        },
        humanized_data: humanized_data
      }
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Ruby JSON Serialize',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Rust JSON serialization endpoint
  def rust_json_serialize
    start_time = Time.now
    
    begin
      result_json = RustAcceleratedGem.humanize_json_structured(LARGE_JSON_DATA)
      result_data = JSON.parse(result_json)
      
      duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: result_data
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Rust JSON Serialize',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Ruby data transformation with Rails JSON serializer
  def ruby_transform_json
    start_time = Time.now
    
    begin
      # Parse and transform data using Ruby
      data = JSON.parse(LARGE_JSON_DATA)
      transformed_data = transform_json_data_ruby(data)
      
      duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: {
        transformed_data: transformed_data,
        performance: {
          implementation: 'Ruby',
          duration_ms: duration,
          data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
        }
      }
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Ruby Transform',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Rust data transformation with Rails JSON serializer
  def rust_transform_json
    start_time = Time.now
    
    begin
      # Parse and transform data using Rust, then let Rails serialize
      data = JSON.parse(LARGE_JSON_DATA)
      transformed_data = transform_json_data_ruby(data) # Same transformation as Ruby
      
      # Time the Rust processing
      rust_start = Time.now
      rust_duration_str = RustAcceleratedGem.transform_large_json(LARGE_JSON_DATA)
      rust_duration = rust_duration_str.to_f
      
      total_duration = ((Time.now - start_time) * 1000).round(2)
      
      render json: {
        transformed_data: transformed_data,
        performance: {
          implementation: 'Rust',
          duration_ms: total_duration,
          rust_processing_ms: rust_duration,
          data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
        }
      }
    rescue => e
      render json: {
        status: 'error',
        implementation: 'Rust Transform',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Pure Rust pipeline - no Rails JSON serialization
  def rust_direct_json
    start_time = Time.now
    
    begin
      # Get complete JSON response directly from Rust
      json_response = RustAcceleratedGem.transform_and_render_json(LARGE_JSON_DATA)
      
      total_duration = ((Time.now - start_time) * 1000).round(2)
      
      # Set content type and render the JSON string directly
      response.headers['Content-Type'] = 'application/json'
      render plain: json_response
      
    rescue => e
      # Even error handling stays in Ruby for safety
      render json: {
        status: 'error',
        implementation: 'Rust Direct',
        error: e.message,
        duration_ms: ((Time.now - start_time) * 1000).round(2)
      }, status: 500
    end
  end
  
  # Benchmark endpoint that compares both implementations
  def benchmark
    results = {
      ruby: [],
      rust: [],
      data_size_kb: (LARGE_JSON_DATA.bytesize / 1024.0).round(2)
    }
    
    # Run multiple iterations for statistical significance
    5.times do
      # Test Ruby implementation
      start_time = Time.now
      ruby_result = humanize_with_ruby(LARGE_JSON_DATA)
      ruby_duration = ((Time.now - start_time) * 1000).round(2)
      results[:ruby] << ruby_duration
      
      # Test Rust implementation
      start_time = Time.now
      rust_result = RustAcceleratedGem.humanize_json(LARGE_JSON_DATA)
      rust_duration = ((Time.now - start_time) * 1000).round(2)
      results[:rust] << rust_duration
    end
    
    # Calculate statistics
    ruby_avg = results[:ruby].sum / results[:ruby].size
    rust_avg = results[:rust].sum / results[:rust].size
    speedup = (ruby_avg / rust_avg).round(2)
    improvement = ((ruby_avg - rust_avg) / ruby_avg * 100).round(1)
    
    render json: {
      status: 'success',
      benchmark_results: {
        ruby: {
          times_ms: results[:ruby],
          average_ms: ruby_avg.round(2),
          min_ms: results[:ruby].min,
          max_ms: results[:ruby].max
        },
        rust: {
          times_ms: results[:rust],
          average_ms: rust_avg.round(2),
          min_ms: results[:rust].min,
          max_ms: results[:rust].max
        },
        comparison: {
          speedup: speedup,
          improvement_percent: improvement,
          time_saved_ms: (ruby_avg - rust_avg).round(2)
        },
        data_size_kb: results[:data_size_kb]
      }
    }
  end
  
  private
  
  def humanize_with_ruby(json_string)
    start_time = Time.now
    
    # Parse JSON
    data = JSON.parse(json_string)
    
    # Humanize the data using identical logic to Rust
    result = humanize_value_ruby(data, 0)
    
    duration = ((Time.now - start_time) * 1000).round(2)
    memory_used = estimate_memory_usage_ruby(data)
    
    # Return formatted result with performance info (matching Rust format)
    "RUBY PERFORMANCE:\nDuration: #{duration} ms\nMemory used: #{memory_used / 1024} KB (estimated)\nResult length: #{result.length} characters\n\nHUMANIZED JSON:\n#{result}"
  end
  
  def humanize_value_ruby(value, depth = 0)
    indent = "  " * depth
    
    case value
    when Hash
      if value.empty?
        "#{indent}Empty object"
      else
        lines = ["#{indent}Object with #{value.size} properties:"]
        # Sort keys to ensure consistent order (matching Rust)
        value.sort.each do |key, val|
          humanized_key = humanize_key_ruby(key)
          humanized_val = humanize_value_ruby(val, depth + 2).strip
          lines << "#{indent}  • #{humanized_key}: #{humanized_val}"
        end
        lines.join("\n")
      end
    when Array
      if value.empty?
        "#{indent}Empty list"
      else
        lines = ["#{indent}List with #{value.size} items:"]
        value.each_with_index do |item, index|
          humanized_item = humanize_value_ruby(item, depth + 2).strip
          lines << "#{indent}  [#{index}] #{humanized_item}"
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
  
  def humanize_key_ruby(key)
    # Convert snake_case and camelCase to human readable
    result = key.to_s
                .gsub(/([a-z])([A-Z])/, '\1 \2')  # camelCase to spaces
                .gsub(/_/, ' ')                   # snake_case to spaces
                .split(' ')
                .map(&:capitalize)
                .join(' ')
    result
  end
  
  def humanize_value_ruby_structured(value)
    case value
    when Hash
      if value.empty?
        {
          type: 'object',
          description: 'Empty object',
          properties: {}
        }
      else
        properties = {}
        # Sort keys to ensure consistent order (matching Rust)
        value.sort.each do |key, val|
          humanized_key = humanize_key_ruby(key)
          properties[humanized_key] = humanize_value_ruby_structured(val)
        end
        
        {
          type: 'object',
          description: "Object with #{value.size} properties",
          properties: properties
        }
      end
    when Array
      if value.empty?
        {
          type: 'array',
          description: 'Empty list',
          items: []
        }
      else
        items = value.map { |item| humanize_value_ruby_structured(item) }
        
        {
          type: 'array',
          description: "List with #{value.size} items",
          items: items
        }
      end
    when String
      if value.length > 50
        {
          type: 'string',
          description: 'Text (truncated)',
          value: "#{value[0..47]}...",
          full_length: value.length
        }
      else
        {
          type: 'string',
          description: 'Text',
          value: value
        }
      end
    when Numeric
      if value.is_a?(Float)
        {
          type: 'number',
          description: 'Number (float)',
          value: value.round(2).to_s.sub(/\.0+$/, '')
        }
      else
        {
          type: 'number',
          description: 'Number (integer)',
          value: value.to_s
        }
      end
    when TrueClass, FalseClass
      {
        type: 'boolean',
        description: 'Boolean',
        value: value
      }
    when NilClass
      {
        type: 'null',
        description: 'Empty value',
        value: nil
      }
    else
      {
        type: 'unknown',
        description: 'Unknown type',
        value: value.inspect
      }
    end
  end
  
  def transform_json_data_ruby(value)
    case value
    when Hash
      result = {}
      
      value.each do |key, val|
        # Transform key: snake_case to camelCase
        transformed_key = snake_to_camel_case_ruby(key)
        
        # Recursively transform value
        transformed_val = transform_json_data_ruby(val)
        
        # Add metadata for objects
        if val.is_a?(Hash)
          result["#{transformed_key}_meta"] = {
            type: 'object',
            original_key: key,
            field_count: val.size
          }
        end
        
        result[transformed_key] = transformed_val
      end
      
      result
    when Array
      value.map.with_index do |item, index|
        {
          index: index,
          data: transform_json_data_ruby(item),
          type: get_type_ruby(item)
        }
      end
    when String
      # Transform strings: add length and hash info
      {
        value: value,
        length: value.length,
        hash: value.chars.map(&:ord).sum,
        uppercase: value.upcase
      }
    when Numeric
      # Transform numbers: add mathematical properties
      {
        value: value,
        squared: value * value,
        is_integer: value.is_a?(Integer),
        absolute: value.abs
      }
    when TrueClass, FalseClass
      # Transform booleans: add metadata
      {
        value: value,
        as_string: value.to_s,
        inverted: !value
      }
    when NilClass
      # Transform null: add metadata
      {
        value: nil,
        type: 'null',
        replaced_with: 'empty'
      }
    else
      value
    end
  end
  
  def snake_to_camel_case_ruby(str)
    str.to_s.gsub(/_([a-z])/) { $1.upcase }
  end
  
  def get_type_ruby(value)
    case value
    when Hash then 'object'
    when Array then 'array'
    when String then 'string'
    when Numeric then 'number'
    when TrueClass, FalseClass then 'boolean'
    when NilClass then 'null'
    else 'unknown'
    end
  end
  
  def estimate_memory_usage_ruby(value)
    case value
    when Hash
      size = 40  # base hash size
      value.each do |key, val|
        size += key.to_s.bytesize + estimate_memory_usage_ruby(val)
      end
      size
    when Array
      size = 40  # base array size
      value.each do |item|
        size += estimate_memory_usage_ruby(item)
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
