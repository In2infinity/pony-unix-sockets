# Tutorial: Your First UDS Connection

This tutorial will guide you through creating your first Unix Domain Socket connection with Pony.

## Prerequisites
- Pony compiler installed
- Basic understanding of Pony actors

## Step 1: Understanding the Basics

Unix Domain Sockets (UDS) provide fast inter-process communication on the same machine. They're like network sockets but:
- No network overhead
- File system based
- Much faster for local communication

## Step 2: Create a Simple Client

Create a file called `hello_client.pony`:

```pony
use "uds"

// Handle connection events
class ClientNotify is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("Connected to server!")
    // Send a message
    conn.write("Hello, Server!".array())
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("Server replied: " + msg)
    // Close after receiving response
    conn.close()
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("Connection closed")

actor Main
  new create(env: Env) =>
    env.out.print("Starting client...")
    let notify = ClientNotify(env)
    UDSConnection("/tmp/tutorial.sock", consume notify)
```

## Step 3: Create a Simple Server

Create `hello_server.pony`:

```pony
use "uds"

class ConnectionHandler is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("Client said: " + msg)
    // Echo back
    conn.write(("Echo: " + msg).array())

class ServerNotify is UDSListenNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref listening(listener: UDSListener ref) =>
    _env.out.print("Server ready on /tmp/tutorial.sock")
  
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    _env.out.print("Client connected!")
    ConnectionHandler(_env)

actor Main
  new create(env: Env) =>
    // Clean up old socket
    @unlink[I32]("/tmp/tutorial.sock".cstring())
    
    env.out.print("Starting server...")
    let notify = ServerNotify(env)
    UDSListener("/tmp/tutorial.sock", consume notify)
```

## Step 4: Compile and Run

```bash
# Compile server
ponyc --path=/path/to/uds -o . hello_server.pony

# Compile client
ponyc --path=/path/to/uds -o . hello_client.pony

# Terminal 1: Start server
./hello_server

# Terminal 2: Run client
./hello_client
```

## Expected Output

Server output:
```
Starting server...
Server ready on /tmp/tutorial.sock
Client connected!
Client said: Hello, Server!
```

Client output:
```
Starting client...
Connected to server!
Server replied: Echo: Hello, Server!
Connection closed
```

## What's Happening?

1. **Server starts** and creates a socket at `/tmp/tutorial.sock`
2. **Client connects** to that socket path
3. **Client sends** "Hello, Server!"
4. **Server receives** and echoes back
5. **Client receives** the echo and closes

## Common Issues

### Permission Denied
- Make sure `/tmp` is writable
- Check that the socket file doesn't exist with wrong permissions

### Connection Refused
- Ensure the server is running before starting the client
- Check the socket path is the same in both programs

## Next Steps

- Try sending multiple messages
- Experiment with different data types
- Look at the [echo server tutorial](02-echo-server.md) for more advanced patterns

---

*For questions or issues, contact: in2infinity2025@gmail.com*
*More resources at: https://dragonfire1.com*