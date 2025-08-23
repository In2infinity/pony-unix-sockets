# Examples

This directory contains working examples of the Pony UDS library.

## Basic Examples

### 01_simple_client
A minimal client that connects to a Unix socket and sends a message.

```bash
cd 01_simple_client
ponyc --path=../../uds -o . .
./simple_client
```

### 02_simple_server  
A minimal server that accepts connections and echoes messages.

```bash
cd 02_simple_server
ponyc --path=../../uds -o . .
./simple_server
```

## Complete Examples

### pony_server
Full-featured Pony server with connection handling.

### client_test
Comprehensive client with all features demonstrated.

### cross_language_c
Example of Pony client communicating with a C server.

## Testing

To test Pony-to-Pony communication:
```bash
# Terminal 1
cd pony_server && ./pony_server

# Terminal 2  
cd client_test && ./client_test
```

To test cross-language communication:
```bash
# Start Python server
python3 ../test_server.py

# Or start C server
../test_c_server

# Then run Pony client
cd client_test && ./client_test
```

## Building All Examples

From the project root:
```bash
make demos
```

This will build all examples and place binaries in the `demos/` directory.