#!/bin/bash
# Comprehensive test suite for Pony UDS Library

set -e

echo "======================================"
echo "   PONY UDS LIBRARY - TEST SUITE"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Test counter
PASSED=0
FAILED=0

# Function to run a test
run_test() {
    local test_name=$1
    local test_cmd=$2
    
    echo -n "Testing $test_name... "
    if eval $test_cmd > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASSED${NC}"
        ((PASSED++))
    else
        echo -e "${RED}✗ FAILED${NC}"
        ((FAILED++))
    fi
}

# Build everything first
echo "Building test components..."
cd ..
make clean > /dev/null 2>&1
make demos > /dev/null 2>&1
cd test

echo ""
echo "Running tests..."
echo ""

# Test 1: Pony-to-Pony communication
echo "1. Pony-to-Pony Communication Test"
echo "-----------------------------------"
../demos/pony_server > server.log 2>&1 &
SERVER_PID=$!
sleep 1

# Modify client to use pony.sock
sed -i 's|"/tmp/test.sock"|"/tmp/pony.sock"|' ../examples/client_test/main.pony 2>/dev/null || true
(cd ../examples/client_test && env CC=gcc ~/.local/share/ponyup/bin/ponyc --path=../../uds -o . . > /dev/null 2>&1)

if ../examples/client_test/client_test | grep -q "PONY-TO-PONY SUCCESS"; then
    echo -e "   ${GREEN}✓ Bidirectional communication working${NC}"
    ((PASSED++))
else
    echo -e "   ${RED}✗ Communication failed${NC}"
    ((FAILED++))
fi

kill $SERVER_PID 2>/dev/null || true
wait $SERVER_PID 2>/dev/null || true

echo ""

# Test 2: Pony-to-Python bridge
echo "2. Pony-to-Python Bridge Test"
echo "------------------------------"
python3 servers/test_server.py > python.log 2>&1 &
PY_PID=$!
sleep 1

# Restore client to use test.sock
sed -i 's|"/tmp/pony.sock"|"/tmp/test.sock"|' ../examples/client_test/main.pony 2>/dev/null || true
(cd ../examples/client_test && env CC=gcc ~/.local/share/ponyup/bin/ponyc --path=../../uds -o . . > /dev/null 2>&1)

if ../examples/client_test/client_test | grep -q "SUCCESS"; then
    echo -e "   ${GREEN}✓ Python bridge working${NC}"
    ((PASSED++))
else
    echo -e "   ${RED}✗ Python bridge failed${NC}"
    ((FAILED++))
fi

kill $PY_PID 2>/dev/null || true
wait $PY_PID 2>/dev/null || true

echo ""

# Test 3: Pony-to-C bridge
echo "3. Pony-to-C Bridge Test"
echo "------------------------"
../demos/test_c_server > c.log 2>&1 &
C_PID=$!
sleep 1

if ../demos/cross_language_c | grep -q "BRIDGE SUCCESS"; then
    echo -e "   ${GREEN}✓ C bridge working${NC}"
    ((PASSED++))
else
    echo -e "   ${RED}✗ C bridge failed${NC}"
    ((FAILED++))
fi

kill $C_PID 2>/dev/null || true
wait $C_PID 2>/dev/null || true

echo ""

# Test 4: Multiple connections
echo "4. Multiple Connection Test"
echo "---------------------------"
../demos/pony_server > multi.log 2>&1 &
SERVER_PID=$!
sleep 1

SUCCESS_COUNT=0
for i in {1..5}; do
    if ../examples/client_test/client_test > /dev/null 2>&1; then
        ((SUCCESS_COUNT++))
    fi
done

if [ $SUCCESS_COUNT -eq 5 ]; then
    echo -e "   ${GREEN}✓ All 5 connections succeeded${NC}"
    ((PASSED++))
else
    echo -e "   ${RED}✗ Only $SUCCESS_COUNT/5 connections succeeded${NC}"
    ((FAILED++))
fi

kill $SERVER_PID 2>/dev/null || true
wait $SERVER_PID 2>/dev/null || true

echo ""

# Test 5: Build system
echo "5. Build System Test"
echo "--------------------"
cd ..
run_test "make clean" "make clean"
run_test "make demos" "make demos"
run_test "make help" "make help"
cd test

echo ""
echo "======================================"
echo "   TEST RESULTS"
echo "======================================"
echo -e "   ${GREEN}Passed: $PASSED${NC}"
echo -e "   ${RED}Failed: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ ALL TESTS PASSED!${NC}"
    echo ""
    echo "The Pony UDS library is fully functional and ready for use!"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    echo ""
    echo "Please check the log files in the test directory for details."
    exit 1
fi