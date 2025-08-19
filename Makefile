# 🔥 Pony UDS Makefile 🔥

PONYC = /home/power/.local/share/ponyup/bin/ponyc
CC_ENV = CC=gcc

.PHONY: all examples test clean help install

all: examples test

# Build all examples
examples: build/basic_client build/echo_server build/hot_swap_demo
	@echo "✅ All examples built successfully!"

build/basic_client: examples/basic_client/main.pony uds/uds.pony
	@mkdir -p build
	@echo "🔨 Building basic client example..."
	@$(CC_ENV) $(PONYC) --path . -o build examples/basic_client --bin-name basic_client

build/echo_server: examples/echo_server/main.pony uds/uds.pony  
	@mkdir -p build
	@echo "🔨 Building echo server example..."
	@$(CC_ENV) $(PONYC) --path . -o build examples/echo_server --bin-name echo_server

build/hot_swap_demo: examples/hot_swap_demo/main.pony uds/uds.pony
	@mkdir -p build
	@echo "🔨 Building hot-swap demo..."
	@$(CC_ENV) $(PONYC) --path . -o build examples/hot_swap_demo --bin-name hot_swap_demo

# Run tests
test: build/test_runner
	@echo "🧪 Running Pony UDS test suite..."
	@./build/test_runner

build/test_runner: test/test_main.pony uds/uds.pony
	@mkdir -p build
	@echo "🔨 Building test suite..."
	@$(CC_ENV) $(PONYC) --path . -o build test/test_main.pony --bin-name test_runner

# Install examples (demonstration)
install-examples: examples
	@echo "📦 Installing examples to /tmp for testing..."
	@cp build/basic_client /tmp/pony-uds-basic-client
	@cp build/echo_server /tmp/pony-uds-echo-server
	@cp build/hot_swap_demo /tmp/pony-uds-hot-swap-demo
	@echo "✅ Examples installed!"
	@echo "Run: /tmp/pony-uds-echo-server & /tmp/pony-uds-basic-client"

# Run quick demo
demo: examples
	@echo "🎭 Running Pony UDS demonstration..."
	@echo "1. Starting echo server in background..."
	@./build/echo_server &
	@echo "2. Waiting for server to start..."
	@sleep 2
	@echo "3. Running client..."
	@./build/basic_client || true
	@echo "4. Stopping server..."
	@pkill -f echo_server || true
	@echo "✅ Demo complete!"

# Performance benchmark
benchmark: examples
	@echo "📊 Running performance benchmark..."
	@./build/echo_server &
	@sleep 1
	@echo "Testing with 1000 rapid connections..."
	@for i in $$(seq 1 1000); do echo "Message $$i" | timeout 1 nc -U /tmp/pony-uds-demo.sock >/dev/null 2>&1 || true; done
	@pkill -f echo_server || true
	@echo "✅ Benchmark complete! Check server output for performance stats."

# Documentation generation  
docs:
	@echo "📚 Generating documentation..."
	@echo "Visit: https://github.com/dragonfire-ai/pony-uds for full docs"

# Clean build artifacts
clean:
	@echo "🧹 Cleaning build artifacts..."
	@rm -rf build/
	@rm -f /tmp/pony-uds-*.sock
	@echo "✅ Clean complete!"

# Help target
help:
	@echo "🔥 Pony UDS Build System 🔥"
	@echo ""
	@echo "Available targets:"
	@echo "  make all           - Build examples and run tests"
	@echo "  make examples      - Build all example programs"
	@echo "  make test          - Run the test suite"  
	@echo "  make demo          - Run interactive demonstration"
	@echo "  make benchmark     - Run performance benchmark"
	@echo "  make install-examples - Install examples to /tmp"
	@echo "  make clean         - Clean build artifacts"
	@echo "  make help          - Show this help"
	@echo ""
	@echo "Example usage:"
	@echo "  make examples && ./build/echo_server &"
	@echo "  ./build/basic_client"
	@echo ""
	@echo "🚀 Revolutionary Unix Domain Sockets for Pony!"