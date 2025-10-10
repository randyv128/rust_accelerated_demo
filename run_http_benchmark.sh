#!/bin/bash

echo "🚀 Starting HTTP Benchmark for Rust vs Ruby Performance"
echo "======================================================="

# Check if test data exists
if [ ! -f "test_data.json" ]; then
    echo "📊 Generating test data..."
    ruby generate_test_data.rb
fi

# Check if Rust gem is compiled
echo "🔧 Ensuring Rust gem is compiled..."
cd ../rust_accelerated_gem
source "$HOME/.cargo/env" && bundle exec rake compile
cd ../rust_accelerated_demo

# Start Rails server in background
echo "🌐 Starting Rails server..."
bundle exec rails server -p 3000 -e production &
SERVER_PID=$!

# Wait for server to start
echo "⏳ Waiting for server to start..."
sleep 5

# Check if server is running
if curl -s http://localhost:3000/up > /dev/null; then
    echo "✅ Server is running on http://localhost:3000"
else
    echo "❌ Server failed to start"
    kill $SERVER_PID 2>/dev/null
    exit 1
fi

# Run the benchmark
echo ""
echo "🏁 Running HTTP benchmark..."
ruby http_benchmark.rb http://localhost:3000 15

# Test individual endpoints
echo ""
echo "🔍 Testing individual endpoints..."
echo "Ruby endpoint:"
curl -s "http://localhost:3000/search/ruby_humanize" | jq '.status, .duration_ms, .result_length'

echo ""
echo "Rust endpoint:"
curl -s "http://localhost:3000/search/rust_humanize" | jq '.status, .duration_ms, .result_length'

echo ""
echo "Built-in benchmark endpoint:"
curl -s "http://localhost:3000/search/benchmark" | jq '.benchmark_results.comparison'

# Cleanup
echo ""
echo "🧹 Cleaning up..."
kill $SERVER_PID 2>/dev/null
wait $SERVER_PID 2>/dev/null

echo "✅ Benchmark complete!"