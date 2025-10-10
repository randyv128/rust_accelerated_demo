# Rust Accelerated Ruby Gem Demo

This repository demonstrates the performance benefits of using Rust extensions in Ruby applications.

## Repository Structure

```
rust_accelerated_demo/
├── rust_accelerated_gem/          # The Rust-accelerated gem source code
│   ├── ext/rust_accelerated_gem/  # Rust extension code
│   │   └── src/lib.rs            # Core Rust implementation
│   ├── lib/                      # Ruby wrapper code
│   ├── Cargo.toml               # Rust dependencies
│   └── rust_accelerated_gem.gemspec # Gem specification
├── app/                         # Rails application
├── performance_comparison.rb    # Basic performance benchmarks
├── json_serialization_benchmark.rb # JSON processing benchmarks
├── http_benchmark.rb           # HTTP endpoint benchmarks
├── ultimate_comparison.rb      # Comprehensive performance tests
├── PERFORMANCE_REPORT.md       # Detailed performance analysis
└── HTTP_BENCHMARK_REPORT.md    # HTTP performance results
```

## Key Features

### Rust Accelerated Gem
- **Fast JSON Processing**: Rust-powered JSON parsing and manipulation
- **Memory Efficient**: Optimized memory usage for large datasets
- **Ruby Integration**: Seamless integration with existing Ruby code
- **Cross-platform**: Supports multiple architectures

### Performance Benchmarks
- **JSON Serialization**: Up to 10x faster JSON processing
- **HTTP Endpoints**: Improved response times for API calls
- **Memory Usage**: Reduced memory footprint
- **Scalability**: Better performance under load

## Getting Started

1. **Install Dependencies**:
   ```bash
   bundle install
   ```

2. **Build the Rust Extension**:
   ```bash
   cd rust_accelerated_gem
   bundle exec rake compile
   ```

3. **Run Benchmarks**:
   ```bash
   ruby performance_comparison.rb
   ruby json_serialization_benchmark.rb
   ruby ultimate_comparison.rb
   ```

4. **Start Rails Server**:
   ```bash
   rails server
   ```

## Performance Results

See `PERFORMANCE_REPORT.md` and `HTTP_BENCHMARK_REPORT.md` for detailed performance analysis and benchmarking results.

## Development

The gem is structured as a standard Ruby gem with Rust extensions:
- Rust code in `rust_accelerated_gem/ext/rust_accelerated_gem/src/`
- Ruby wrapper in `rust_accelerated_gem/lib/`
- Tests in `rust_accelerated_gem/test/`

## License

MIT License - see LICENSE files for details.