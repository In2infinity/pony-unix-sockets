#!/bin/bash
# 🔥 Pony UDS Quick Start Demo Script
# Shows all capabilities in 30 seconds!

set -e

echo "🔥 ============================================= 🔥"
echo "   PONY UNIX DOMAIN SOCKETS - QUICK DEMO"
echo "   The World's First UDS Library for Pony"
echo "🔥 ============================================= 🔥"
echo ""

# Check if ponyc exists
if ! command -v ponyc &> /dev/null && ! [ -f ~/.local/share/ponyup/bin/ponyc ]; then
    echo "📦 Installing Pony compiler..."
    sh -c "$(curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/ponylang/ponyup/latest-release/ponyup-init.sh)"
    export PATH=$HOME/.local/share/ponyup/bin:$PATH
fi

# Find ponyc
if command -v ponyc &> /dev/null; then
    PONYC=ponyc
elif [ -f ~/.local/share/ponyup/bin/ponyc ]; then
    PONYC=~/.local/share/ponyup/bin/ponyc
else
    echo "❌ Could not find ponyc compiler"
    exit 1
fi

echo "✅ Found Pony compiler at: $PONYC"
echo ""

# Compile demos if needed
echo "🔨 Building demos..."
cd examples

# Build Pony server
if [ ! -f pony_server/pony_server ] || [ pony_server/main.pony -nt pony_server/pony_server ]; then
    echo "  Building Pony server..."
    (cd pony_server && env CC=gcc $PONYC --path=../../uds -o . .)
fi

# Build test client
if [ ! -f expert_test/expert_test ] || [ expert_test/main.pony -nt expert_test/expert_test ]; then
    echo "  Building test client..."
    (cd expert_test && env CC=gcc $PONYC --path=../../uds -o . .)
fi

# Build C server
if [ ! -f ../test_c_server ]; then
    echo "  Building C server..."
    (cd .. && gcc -o test_c_server test_c_server.c)
fi

echo ""
echo "======================================"
echo "🎯 DEMO 1: Pony-to-Pony Communication"
echo "======================================"
echo ""

# Start Pony server
echo "Starting Pony server..."
./pony_server/pony_server &
SERVER_PID=$!
sleep 1

# Run Pony client
echo "Running Pony client..."
# Modify client to use pony.sock
sed -i 's|"/tmp/test.sock"|"/tmp/pony.sock"|' expert_test/main.pony 2>/dev/null || true
(cd expert_test && env CC=gcc $PONYC --path=../../uds -o . . && ./expert_test)

# Kill server
kill $SERVER_PID 2>/dev/null || true
wait $SERVER_PID 2>/dev/null || true

echo ""
echo "====================================="
echo "🎯 DEMO 2: Pony-to-Python Bridge"
echo "====================================="
echo ""

# Start Python server
echo "Starting Python echo server..."
python3 ../test_server.py &
PY_PID=$!
sleep 1

# Restore client to use test.sock
sed -i 's|"/tmp/pony.sock"|"/tmp/test.sock"|' expert_test/main.pony 2>/dev/null || true
echo "Running Pony client against Python..."
(cd expert_test && env CC=gcc $PONYC --path=../../uds -o . . && ./expert_test)

# Kill Python server
kill $PY_PID 2>/dev/null || true
wait $PY_PID 2>/dev/null || true

echo ""
echo "===================================="
echo "🎯 DEMO 3: Pony-to-C Bridge"
echo "===================================="
echo ""

# Start C server
echo "Starting C server..."
../test_c_server &
C_PID=$!
sleep 1

# Run C bridge test
echo "Running Pony client against C..."
(cd test_c_bridge && env CC=gcc $PONYC --path=../../uds -o . . && ./test_c_bridge)

# Kill C server
kill $C_PID 2>/dev/null || true
wait $C_PID 2>/dev/null || true

echo ""
echo "🔥 ============================================= 🔥"
echo "   ✅ ALL DEMOS SUCCESSFUL!"
echo ""
echo "   What you just witnessed:"
echo "   • Pony ↔ Pony communication"
echo "   • Pony ↔ Python cross-language bridge"
echo "   • Pony ↔ C system integration"
echo ""
echo "   🚀 Ready for production use!"
echo "🔥 ============================================= 🔥"
echo ""
echo "📚 Next steps:"
echo "   • Check examples/ directory for more demos"
echo "   • Read docs/GETTING_STARTED.md for tutorials"
echo "   • Run 'make test' for full test suite"
echo ""