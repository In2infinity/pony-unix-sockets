# 🚀 Getting Started with Pony UDS

Welcome to the Pony Unix Domain Sockets library! This guide will have you up and running in minutes.

## 📋 Prerequisites

- **Operating System**: Linux or macOS
- **Pony Compiler**: Version 0.59.0 or later
- **C Compiler**: gcc or clang (for building)

## 🎯 Quick Start Options

### Option 1: Use Pre-Built Demos (Fastest!)

If you just want to see it work:

```bash
# Download pre-built demos
wget https://github.com/In2infinity/pony-unix-sockets/releases/latest/download/demos.tar.gz
tar -xzf demos.tar.gz
cd demos

# Run Pony-to-Pony test
./pony_server &
./pony_client
```

### Option 2: Build from Source

```bash
# Clone repository
git clone https://github.com/In2infinity/pony-unix-sockets.git
cd pony-unix-sockets

# Build everything
make all

# Run quick test
make quicktest
```

### Option 3: Docker (Zero Setup)

```bash
docker run -it colinpower/pony-uds
# Inside container:
./quickstart.sh
```

## 📚 Your First UDS Program

### Step 1: Create a Simple Client

Create `my_client.pony`:

```pony
use "uds"

// Define how to handle events
class MyNotify is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("Connected! Sending message...")
    conn.write("Hello, Server!".array())
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("Server said: " + msg)
    conn.close()
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("Connection closed")

actor Main
  new create(env: Env) =>
    // Connect to server
    let notify = MyNotify(env)
    UDSConnection("/tmp/my.sock", consume notify)
```

### Step 2: Create a Simple Server

Create `my_server.pony`:

```pony
use "uds"

// Handle connections
class ConnectionHandler is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("Client said: " + msg)
    
    // Echo back
    conn.write(("Echo: " + msg).array())

// Accept connections
class ServerNotify is UDSListenNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref listening(listener: UDSListener ref) =>
    _env.out.print("Server listening on /tmp/my.sock")
  
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    _env.out.print("Client connected!")
    ConnectionHandler(_env)

actor Main
  new create(env: Env) =>
    let notify = ServerNotify(env)
    UDSListener("/tmp/my.sock", consume notify)
```

### Step 3: Compile and Run

```bash
# Compile server
ponyc --path=/path/to/uds -o . my_server.pony

# Compile client  
ponyc --path=/path/to/uds -o . my_client.pony

# Run server (in one terminal)
./my_server

# Run client (in another terminal)
./my_client
```

## 🔄 Cross-Language Communication

One of the powerful features is talking to other languages!

### Python Server Example

```python
# python_server.py
import socket
import os

# Remove old socket
if os.path.exists('/tmp/python.sock'):
    os.unlink('/tmp/python.sock')

# Create Unix socket
server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
server.bind('/tmp/python.sock')
server.listen(1)

print("Python server listening...")

while True:
    conn, addr = server.accept()
    data = conn.recv(1024)
    print(f"Received: {data.decode()}")
    conn.send(f"Python says: {data.decode()}".encode())
    conn.close()
```

Now your Pony client can connect to `/tmp/python.sock`!

## 🎨 Key Concepts

### 1. **Actors** 
Pony uses actors for concurrency. Each `UDSConnection` is an actor.

### 2. **Capabilities**
- `iso` = isolated (only one reference)
- `val` = immutable value
- `ref` = mutable reference

### 3. **Notifications**
The `UDSNotify` interface lets you handle events:
- `connected()` - Connection established
- `received()` - Data arrived
- `closed()` - Connection closed

### 4. **Non-blocking I/O**
Everything is async! No blocking calls.

## 🔧 Common Patterns

### Echo Server
```pony
fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
  conn.write(data)  // Echo back
```

### Request-Response
```pony
fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
  let request = String.from_array(data)
  let response = process_request(request)
  conn.write(response.array())
```

### Broadcasting
```pony
// Keep track of connections
let _connections: Array[UDSConnection tag] = Array[UDSConnection tag]

// Broadcast to all
for conn in _connections.values() do
  conn.write(message.array())
end
```

## 🐛 Troubleshooting

### Permission Denied
```bash
# Socket files need write permission to parent directory
chmod 755 /tmp
```

### Address Already in Use
```bash
# Remove old socket file
rm /tmp/my.sock
```

### Connection Refused
```bash
# Make sure server is running first
# Check socket path matches between client and server
```

## 📖 Next Steps

1. **[Build a Chat Server](tutorials/chat-server.md)** - Multi-client chat
2. **[Performance Tuning](tutorials/performance.md)** - Optimize for speed
3. **[Production Deployment](tutorials/production.md)** - Best practices

## 💡 Tips

- Always handle all notification callbacks
- Use `recover` blocks for capability conversions
- Test with `make quicktest` after changes
- Check `examples/` for working code

## 🆘 Getting Help

- **GitHub Issues**: [Report bugs](https://github.com/In2infinity/pony-unix-sockets/issues)
- **Discussions**: [Ask questions](https://github.com/In2infinity/pony-unix-sockets/discussions)
- **Pony Zulip**: [Chat with community](https://ponylang.zulipchat.com)

---

Ready to build something amazing? You now have the fastest local IPC in Pony! 🚀