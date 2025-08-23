// Simple UDS Server Example
// Shows basic server setup and connection handling

use "../../uds"

class ConnectionHandler is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("✅ Client connected!")
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("📨 Received: " + msg)
    
    // Send response
    let response = "Server says: " + msg
    _env.out.print("📤 Sending: " + response)
    conn.write(response.array())
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("👋 Client disconnected")

class ServerNotify is UDSListenNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref listening(listener: UDSListener ref) =>
    _env.out.print("🔥 Server listening on /tmp/demo.sock")
    _env.out.print("Waiting for connections...")
  
  fun ref listen_failed(listener: UDSListener ref, error: String val) =>
    _env.out.print("❌ Failed to start server: " + error)
  
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    _env.out.print("🤝 Accepting new connection...")
    ConnectionHandler(_env)

actor Main
  new create(env: Env) =>
    env.out.print("🔥 Simple UDS Server Example")
    
    // Clean up old socket
    @unlink[I32]("/tmp/demo.sock".cstring())
    
    let notify = ServerNotify(env)
    UDSListener("/tmp/demo.sock", consume notify)