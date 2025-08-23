// 🔥 PONY UDS SERVER - Pure Pony-to-Pony Communication 🔥
// Tests if Pony can talk to Pony via Unix sockets

use "../../uds"

use @unlink[I32](pathname: Pointer[U8 val] tag)

class ConnectionHandler is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("✅ Client connected!")
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("📨 Received: " + msg)
    
    // Echo back
    let response = recover val "Pony says: " + msg end
    conn.write(response.array())
    _env.out.print("📤 Sent: " + response)
  
  fun ref connect_failed(conn: UDSConnection ref, reason: String) =>
    _env.out.print("❌ Connection failed: " + reason)
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("👋 Connection closed")

class ServerNotify is UDSListenNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref listening(listener: UDSListener ref) =>
    _env.out.print("🔥 Pony UDS Server listening on /tmp/pony.sock")
  
  fun ref listen_failed(listener: UDSListener ref, error_msg: String val) =>
    _env.out.print("❌ Listen failed: " + error_msg)
  
  fun ref connection_accepted(listener: UDSListener ref): UDSNotify iso^ =>
    _env.out.print("🤝 Accepting new connection...")
    ConnectionHandler(_env)

actor Main
  new create(env: Env) =>
    env.out.print("🔥 PONY-TO-PONY UDS TEST SERVER")
    env.out.print("Creating Unix socket server at /tmp/pony.sock...")
    
    // Remove old socket if exists
    @unlink[I32]("/tmp/pony.sock".cstring())
    
    let notify = ServerNotify(env)
    let server = UDSListener("/tmp/pony.sock", consume notify)
    
    env.out.print("Server ready for Pony clients!")