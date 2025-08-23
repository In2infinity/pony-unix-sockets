// Simple UDS Client Example
// Shows basic connection and messaging

use "../../uds"

class ClientNotify is UDSNotify
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("✅ Connected to server!")
    _env.out.print("📤 Sending: Hello from Pony!")
    conn.write("Hello from Pony!".array())
  
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let msg = String.from_array(data)
    _env.out.print("📨 Received: " + msg)
    conn.close()
  
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("👋 Connection closed")

actor Main
  new create(env: Env) =>
    env.out.print("🔥 Simple UDS Client Example")
    env.out.print("Connecting to /tmp/demo.sock...")
    
    let notify = ClientNotify(env)
    UDSConnection("/tmp/demo.sock", consume notify)