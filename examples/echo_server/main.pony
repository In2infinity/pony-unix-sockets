// 🔥 Echo Server Example 🔥
// Demonstrates UDS server that echoes back received messages

use "uds"
use "collections"

actor Main
  """
  Echo server example using Unix Domain Sockets
  
  Usage:
    ponyc examples/echo_server && ./echo_server
    
  Then in another terminal:
    echo "Hello World" | nc -U /tmp/pony-uds-demo.sock
  """
  
  new create(env: Env) =>
    env.out.print("🔥 Pony UDS Echo Server Example 🔥")
    
    let socket_path = "/tmp/pony-uds-demo.sock"
    env.out.print("Starting server on: " + socket_path)
    
    // Create server
    let notify = ServerNotify(env)
    let server = UDSListener(socket_path, consume notify)
    
    env.out.print("Server ready! Send messages with:")
    env.out.print("  echo 'Hello' | nc -U " + socket_path)
    env.out.print("Press Ctrl+C to stop")

class ServerNotify is UDSListenNotify
  """Notification handler for server listener"""
  let _env: Env
  
  new create(env: Env) =>
    _env = env
    
  fun ref listening(listener: UDSListener ref): None val =>
    _env.out.print("🔥 Server listening successfully!")
    
  fun ref listen_failed(listener: UDSListener ref, error: String val): None val =>
    _env.err.print("❌ Server failed to start: " + error)
    
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    """Return notifier for new client connection"""
    _env.out.print("📞 New client connected")
    EchoConnectionNotify(_env)

class EchoConnectionNotify is UDSNotify
  """Handles individual client connections"""
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
    
  fun ref connected(conn: UDSConnection ref): None val =>
    _env.out.print("✅ Client connection established")
    
  fun ref received(conn: UDSConnection ref, data: Array[U8] val): None val =>
    let message = String.from_array(data)
    _env.out.print("📨 Received: " + message)
    
    // Echo back the message with prefix
    let response = "Echo: " + message
    conn.write(response.array())
    _env.out.print("📤 Sent back: " + response)
    
  fun ref closed(conn: UDSConnection ref): None val =>
    _env.out.print("👋 Client disconnected")
    
  fun ref connect_failed(conn: UDSConnection ref, error: String val): None val =>
    _env.err.print("❌ Client connection failed: " + error)