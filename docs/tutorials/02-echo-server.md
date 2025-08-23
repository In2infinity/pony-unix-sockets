# Tutorial: Building an Echo Server

Learn how to build a robust echo server that handles multiple clients.

## What You'll Build

An echo server that:
- Accepts multiple connections
- Echoes messages back to clients
- Handles disconnections gracefully
- Logs all activity

## The Complete Code

```pony
use "uds"
use "collections"

// Track each client connection
class ClientHandler is UDSNotify
  let _env: Env
  let _id: U64
  
  new iso create(env: Env, id: U64) =>
    _env = env
    _id = id
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("[Client " + _id.string() + "] Connected")
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("[Client " + _id.string() + "] Message: " + msg)
    
    // Echo with client ID
    let response = "[Echo " + _id.string() + "] " + msg
    conn.write(response.array())
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("[Client " + _id.string() + "] Disconnected")

// Server that tracks connections
class EchoServer is UDSListenNotify
  let _env: Env
  var _client_counter: U64 = 0
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref listening(listener: UDSListener ref) =>
    _env.out.print("=" * 40)
    _env.out.print("Echo Server Ready")
    _env.out.print("Socket: /tmp/echo.sock")
    _env.out.print("=" * 40)
  
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    _client_counter = _client_counter + 1
    _env.out.print("New connection! (Total: " + _client_counter.string() + ")")
    ClientHandler(_env, _client_counter)

actor Main
  new create(env: Env) =>
    // Clean up
    @unlink[I32]("/tmp/echo.sock".cstring())
    
    env.out.print("Starting Echo Server...")
    let server = EchoServer(env)
    UDSListener("/tmp/echo.sock", consume server)
```

## Testing Your Server

### Test Client

```pony
use "uds"
use "time"

class TestClient is UDSNotify
  let _env: Env
  let _name: String
  var _count: U32 = 0
  
  new iso create(env: Env, name: String) =>
    _env = env
    _name = name
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print(_name + ": Connected!")
    // Send first message
    conn.write((_name + " says hello!").array())
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print(_name + " got: " + msg)
    
    _count = _count + 1
    if _count < 3 then
      // Send more messages
      let next_msg = _name + " message " + _count.string()
      conn.write(next_msg.array())
    else
      // Done, disconnect
      conn.close()
    end
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print(_name + ": Done!")

actor Main
  new create(env: Env) =>
    // Create multiple test clients
    let client1 = TestClient(env, "Alice")
    UDSConnection("/tmp/echo.sock", consume client1)
    
    let client2 = TestClient(env, "Bob")
    UDSConnection("/tmp/echo.sock", consume client2)
```

## Running the Test

```bash
# Terminal 1: Start server
./echo_server

# Terminal 2: Run test clients
./test_client
```

## Expected Output

Server:
```
Starting Echo Server...
========================================
Echo Server Ready
Socket: /tmp/echo.sock
========================================
New connection! (Total: 1)
[Client 1] Connected
[Client 1] Message: Alice says hello!
New connection! (Total: 2)
[Client 2] Connected
[Client 2] Message: Bob says hello!
[Client 1] Message: Alice message 1
[Client 2] Message: Bob message 1
[Client 1] Disconnected
[Client 2] Disconnected
```

## Key Concepts

### 1. Connection Tracking
Each client gets a unique ID for logging and debugging.

### 2. Stateful Handlers
The `ClientHandler` maintains state for each connection.

### 3. Clean Shutdown
Clients close gracefully after sending their messages.

## Exercises

1. **Add timestamps** to server logs
2. **Limit connections** to a maximum number
3. **Add commands** like "QUIT" or "STATS"
4. **Broadcast messages** to all connected clients

## Performance Tips

- Use `recover` blocks for efficient memory management
- Batch small messages when possible
- Consider connection pooling for high-traffic scenarios

## Next Steps

- [Cross-Language Communication](03-cross-language.md)
- [Production Deployment Guide](../production.md)

---

*Need help? Contact: in2infinity2025@gmail.com*
*Visit: https://dragonfire1.com for more examples*