use magnus::{define_module, method, function, prelude::*, Error, Object, RClass};
use serde_json::{Value, Map};
use std::time::Instant;

// Placeholder function for initial setup
fn hello(subject: String) -> String {
    format!("Hello from Rust, {}!", subject)
}

// JSON Humanizer implementation in Rust (returns formatted string)
fn humanize_json(json_string: String) -> Result<String, Error> {
    let start_time = Instant::now();
    
    // Parse JSON
    let data: Value = match serde_json::from_str(&json_string) {
        Ok(data) => data,
        Err(e) => return Err(Error::new(magnus::exception::runtime_error(), format!("JSON parse error: {}", e))),
    };
    
    // Humanize the data
    let result = humanize_value(&data, 0);
    
    let duration = start_time.elapsed().as_millis() as f64;
    let memory_used = estimate_memory_usage(&data);
    
    // Return formatted result with performance info
    Ok(format!("RUST PERFORMANCE:\nDuration: {} ms\nMemory used: {} KB (estimated)\nResult length: {} characters\n\nHUMANIZED JSON:\n{}", 
               duration, 
               memory_used / 1024, 
               result.len(), 
               result))
}

// Data transformation function that returns processing time
fn transform_large_json(json_string: String) -> Result<String, Error> {
    let start_time = Instant::now();
    
    // Parse JSON
    let data: Value = match serde_json::from_str(&json_string) {
        Ok(data) => data,
        Err(e) => return Err(Error::new(magnus::exception::runtime_error(), format!("JSON parse error: {}", e))),
    };
    
    // Perform data transformations (same as Ruby version)
    let _transformed = transform_json_data(&data);
    
    let duration = start_time.elapsed().as_millis() as f64;
    
    // Return just the duration - Rails will handle the data
    Ok(duration.to_string())
}

// Complete Rust-to-JSON pipeline - no Ruby/Rails JSON serialization
fn transform_and_render_json(json_string: String) -> Result<String, Error> {
    let start_time = Instant::now();
    
    // Parse JSON
    let data: Value = match serde_json::from_str(&json_string) {
        Ok(data) => data,
        Err(e) => return Err(Error::new(magnus::exception::runtime_error(), format!("JSON parse error: {}", e))),
    };
    
    // Perform data transformations
    let transformed_data = transform_json_data(&data);
    
    let duration = start_time.elapsed().as_millis() as f64;
    let data_size_kb = json_string.len() / 1024;
    
    // Create final JSON response entirely in Rust
    let response = serde_json::json!({
        "transformed_data": transformed_data,
        "performance": {
            "implementation": "Rust Direct",
            "duration_ms": duration,
            "data_size_kb": data_size_kb,
            "pipeline": "rust_parse_transform_serialize"
        }
    });
    
    // Return final JSON string - no Ruby serialization needed
    Ok(response.to_string())
}

fn transform_json_data(value: &Value) -> Value {
    match value {
        Value::Object(obj) => {
            let mut result = serde_json::Map::new();
            
            for (key, val) in obj {
                // Transform key: snake_case to camelCase
                let transformed_key = snake_to_camel_case(key);
                
                // Recursively transform value
                let transformed_val = transform_json_data(val);
                
                // Add metadata for objects
                if val.is_object() {
                    result.insert(format!("{}_meta", transformed_key), serde_json::json!({
                        "type": "object",
                        "original_key": key,
                        "field_count": val.as_object().unwrap().len()
                    }));
                }
                
                result.insert(transformed_key, transformed_val);
            }
            
            Value::Object(result)
        },
        Value::Array(arr) => {
            let mut transformed_items = Vec::new();
            
            for (index, item) in arr.iter().enumerate() {
                let mut item_with_meta = serde_json::Map::new();
                item_with_meta.insert("index".to_string(), Value::Number(serde_json::Number::from(index)));
                item_with_meta.insert("data".to_string(), transform_json_data(item));
                
                // Add type information
                let item_type = match item {
                    Value::Object(_) => "object",
                    Value::Array(_) => "array", 
                    Value::String(_) => "string",
                    Value::Number(_) => "number",
                    Value::Bool(_) => "boolean",
                    Value::Null => "null"
                };
                item_with_meta.insert("type".to_string(), Value::String(item_type.to_string()));
                
                transformed_items.push(Value::Object(item_with_meta));
            }
            
            Value::Array(transformed_items)
        },
        Value::String(s) => {
            // Transform strings: add length and hash info
            serde_json::json!({
                "value": s,
                "length": s.len(),
                "hash": s.chars().map(|c| c as u32).sum::<u32>(),
                "uppercase": s.to_uppercase()
            })
        },
        Value::Number(n) => {
            // Transform numbers: add mathematical properties
            if let Some(f) = n.as_f64() {
                serde_json::json!({
                    "value": f,
                    "squared": f * f,
                    "is_integer": f.fract() == 0.0,
                    "absolute": f.abs()
                })
            } else {
                value.clone()
            }
        },
        Value::Bool(b) => {
            // Transform booleans: add metadata
            serde_json::json!({
                "value": b,
                "as_string": b.to_string(),
                "inverted": !b
            })
        },
        Value::Null => {
            // Transform null: add metadata
            serde_json::json!({
                "value": null,
                "type": "null",
                "replaced_with": "empty"
            })
        }
    }
}

fn snake_to_camel_case(s: &str) -> String {
    let mut result = String::new();
    let mut capitalize_next = false;
    
    for ch in s.chars() {
        if ch == '_' {
            capitalize_next = true;
        } else if capitalize_next {
            result.push(ch.to_uppercase().next().unwrap_or(ch));
            capitalize_next = false;
        } else {
            result.push(ch);
        }
    }
    
    result
}

fn humanize_value_structured(value: &Value) -> Value {
    match value {
        Value::Object(obj) => {
            if obj.is_empty() {
                serde_json::json!({
                    "type": "object",
                    "description": "Empty object",
                    "properties": {}
                })
            } else {
                let mut properties = serde_json::Map::new();
                // Sort keys for consistent output
                let mut sorted_keys: Vec<_> = obj.keys().collect();
                sorted_keys.sort();
                
                for key in sorted_keys {
                    let val = &obj[key];
                    let humanized_key = humanize_key(key);
                    properties.insert(humanized_key, humanize_value_structured(val));
                }
                
                serde_json::json!({
                    "type": "object",
                    "description": format!("Object with {} properties", obj.len()),
                    "properties": properties
                })
            }
        },
        Value::Array(arr) => {
            if arr.is_empty() {
                serde_json::json!({
                    "type": "array",
                    "description": "Empty list",
                    "items": []
                })
            } else {
                let items: Vec<Value> = arr.iter()
                    .map(|item| humanize_value_structured(item))
                    .collect();
                
                serde_json::json!({
                    "type": "array",
                    "description": format!("List with {} items", arr.len()),
                    "items": items
                })
            }
        },
        Value::String(s) => {
            if s.len() > 50 {
                serde_json::json!({
                    "type": "string",
                    "description": "Text (truncated)",
                    "value": format!("{}...", &s[0..47]),
                    "full_length": s.len()
                })
            } else {
                serde_json::json!({
                    "type": "string",
                    "description": "Text",
                    "value": s
                })
            }
        },
        Value::Number(n) => {
            if n.is_f64() {
                let val = n.as_f64().unwrap();
                let formatted = format!("{:.2}", val);
                let trimmed = formatted.trim_end_matches('0').trim_end_matches('.');
                serde_json::json!({
                    "type": "number",
                    "description": "Number (float)",
                    "value": trimmed
                })
            } else {
                serde_json::json!({
                    "type": "number", 
                    "description": "Number (integer)",
                    "value": n.to_string()
                })
            }
        },
        Value::Bool(b) => {
            serde_json::json!({
                "type": "boolean",
                "description": "Boolean",
                "value": b
            })
        },
        Value::Null => {
            serde_json::json!({
                "type": "null",
                "description": "Empty value",
                "value": null
            })
        }
    }
}

fn humanize_value(value: &Value, depth: usize) -> String {
    let indent = "  ".repeat(depth);
    
    match value {
        Value::Object(obj) => {
            if obj.is_empty() {
                format!("{}Empty object", indent)
            } else {
                let mut lines = vec![format!("{}Object with {} properties:", indent, obj.len())];
                // Sort keys to ensure consistent order (matching Ruby)
                let mut sorted_keys: Vec<_> = obj.keys().collect();
                sorted_keys.sort();
                for key in sorted_keys {
                    let val = &obj[key];
                    let humanized_key = humanize_key(key);
                    let humanized_val = humanize_value(val, depth + 2).trim().to_string();
                    lines.push(format!("{}  • {}: {}", indent, humanized_key, humanized_val));
                }
                lines.join("\n")
            }
        },
        Value::Array(arr) => {
            if arr.is_empty() {
                format!("{}Empty list", indent)
            } else {
                let mut lines = vec![format!("{}List with {} items:", indent, arr.len())];
                for (index, item) in arr.iter().enumerate() {
                    let humanized_item = humanize_value(item, depth + 2).trim().to_string();
                    lines.push(format!("{}  [{}] {}", indent, index, humanized_item));
                }
                lines.join("\n")
            }
        },
        Value::String(s) => {
            if s.len() > 50 {
                format!("{}Text: \"{}...\"", indent, &s[0..47])
            } else {
                format!("{}Text: \"{}\"", indent, s)
            }
        },
        Value::Number(n) => {
            if n.is_f64() {
                let val = n.as_f64().unwrap();
                // Format like Ruby - remove trailing zeros
                let formatted = format!("{:.2}", val);
                let trimmed = formatted.trim_end_matches('0').trim_end_matches('.');
                format!("{}Number: {}", indent, trimmed)
            } else {
                format!("{}Number: {}", indent, n)
            }
        },
        Value::Bool(b) => format!("{}Boolean: {}", indent, b),
        Value::Null => format!("{}Empty value", indent),
    }
}

fn humanize_key(key: &str) -> String {
    // Convert snake_case and camelCase to human readable
    let mut result = String::new();
    let mut chars = key.chars().peekable();
    let mut first_word = true;
    
    while let Some(ch) = chars.next() {
        if ch == '_' {
            result.push(' ');
            first_word = false;
        } else if ch.is_uppercase() && !first_word {
            result.push(' ');
            result.push(ch.to_lowercase().next().unwrap());
        } else if first_word {
            result.push(ch.to_uppercase().next().unwrap());
            first_word = false;
        } else {
            result.push(ch);
        }
    }
    
    // Capitalize each word
    result.split_whitespace()
        .map(|word| {
            let mut chars = word.chars();
            match chars.next() {
                None => String::new(),
                Some(first) => first.to_uppercase().collect::<String>() + chars.as_str(),
            }
        })
        .collect::<Vec<_>>()
        .join(" ")
}

fn estimate_memory_usage(value: &Value) -> usize {
    match value {
        Value::Object(obj) => {
            let mut size = 40; // base hash size (matching Ruby)
            for (key, val) in obj {
                size += key.len() + estimate_memory_usage(val);
            }
            size
        },
        Value::Array(arr) => {
            let mut size = 40; // base array size (matching Ruby)
            for item in arr {
                size += estimate_memory_usage(item);
            }
            size
        },
        Value::String(s) => s.len(),
        Value::Number(_) => 8, // approximate size (matching Ruby)
        Value::Bool(_) => 1,   // matching Ruby
        Value::Null => 0,      // matching Ruby
    }
}

// OpenSearch client initialization - returns a new instance
fn opensearch_client_new(rb_self: RClass) -> Result<magnus::Value, Error> {
    let instance = rb_self.new_instance(())?;
    Ok(instance)
}

// Initialize method for instances
fn opensearch_client_initialize(_self: magnus::Value) -> Result<(), Error> {
    // Placeholder initialization
    Ok(())
}

// Placeholder search method - needs to accept self parameter for instance method
fn opensearch_client_search(_self: magnus::Value, query: String) -> String {
    format!("Search results from Rust: {}", query)
}

#[magnus::init]
fn init() -> Result<(), Error> {
    let module = define_module("RustAcceleratedGem")?;
    
    // Add the hello method for testing
    module.define_singleton_method("hello", function!(hello, 1))?;
    
    // Add the JSON humanizer methods
    module.define_singleton_method("humanize_json", function!(humanize_json, 1))?;

    module.define_singleton_method("transform_large_json", function!(transform_large_json, 1))?;
    module.define_singleton_method("transform_and_render_json", function!(transform_and_render_json, 1))?;
    
    // Define OpenSearchClient class within the module
    let opensearch_class = module.define_class("OpenSearchClient", magnus::class::object())?;
    opensearch_class.define_singleton_method("new", method!(opensearch_client_new, 0))?;
    opensearch_class.define_method("initialize", method!(opensearch_client_initialize, 0))?;
    opensearch_class.define_method("search", method!(opensearch_client_search, 1))?;
    
    Ok(())
}
