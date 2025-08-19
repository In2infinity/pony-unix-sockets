// 🔥 Basic UDS Client Example 🔥
// Demonstrates simple client connection to Unix Domain Socket

use "uds"

actor Main
  """
  Basic UDS client example
  
  Usage:
    ponyc examples/basic_client && ./basic_client
    
  Expected output:
    UDS: Connecting to /tmp/pony-uds-demo.sock
    UDS: Connected
    UDS: Sent message: Hello from Pony UDS client!
    UDS: Connection closed
  """
  
  new create(env: Env) =>
    env.out.print("🔥 Pony UDS Basic Client Example 🔥")
    
    let socket_path = "/tmp/pony-uds-demo.sock"
    env.out.print("Connecting to: " + socket_path)
    
    // Create notification handler
    let notify = ClientNotify(env)
    
    // Connect to service
    let conn = UDSConnection(socket_path, consume notify)
    
    // Send a message
    let message = "Hello from Pony UDS client!"
    conn.write(message.array())
    env.out.print("Sent message: " + message)

class ClientNotify is UDSNotify
  """Notification handler for client connection"""
  let _env: Env
  
  new create(env: Env) =>
    _env = env
    
  fun ref connecting(conn: UDSConnection ref) =>
    _env.out.print("UDS: Connecting...")
    
  fun ref connected(conn: UDSConnection ref) =>
    _env.out.print("UDS: Connected successfully! 🔥")
    
  fun ref connect_failed(conn: UDSConnection ref, error_msg: String val) =>
    _env.err.print("UDS: Connection failed - " + error_msg)
    _env.err.print("Make sure the server is running first!")
    
  fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
    let message = String.from_array(data)
    _env.out.print("UDS: Received response: " + message)
    
    // Close connection after receiving response
    conn.close()
    
  fun ref closed(conn: UDSConnection ref) =>
    _env.out.print("UDS: Connection closed cleanly ✅")