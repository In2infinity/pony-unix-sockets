// 🔥 ASYNC UDS DEMO - Non-blocking Unix Domain Sockets 🔥
// Shows the power of ASIO event-driven architecture

use "../../uds"
use "promises"

class AsyncNotify is UDSNotify
  """Handle async UDS events"""
  let _env: Env
  
  new iso create(env: Env) =>
    _env = env
  
  fun ref connected(conn: UDSAsyncConnection ref) =>
    _env.out.print("🔥 CONNECTED! Non-blocking connection established!")
    conn.write("Hello from async Pony UDS!")
  
  fun ref received(conn: UDSAsyncConnection ref, data: Array[U8] iso,
    times: USize): Bool =>
    let msg = String.from_array(consume data)
    _env.out.print("📨 Received: " + msg)
    
    // Echo back with prefix
    conn.write("Echo: " + msg)
    
    // Continue reading
    true
  
  fun ref connect_failed(conn: UDSAsyncConnection ref, reason: String) =>
    _env.out.print("❌ Connection failed: " + reason)
  
  fun ref closed(conn: UDSAsyncConnection ref) =>
    _env.out.print("👋 Connection closed")
  
  fun ref throttled(conn: UDSAsyncConnection ref) =>
    _env.out.print("⚠️ Backpressure applied - socket buffer full")
  
  fun ref unthrottled(conn: UDSAsyncConnection ref) =>
    _env.out.print("✅ Backpressure released - ready to write")

actor Main
  new create(env: Env) =>
    env.out.print("🚀 Async UDS Demo - ASIO Event-Driven Architecture")
    env.out.print("Creating non-blocking connection to /tmp/async-test.sock")
    
    // Create async connection
    let notify = AsyncNotify(env)
    let conn = UDSAsyncConnection("/tmp/async-test.sock", consume notify)
    
    // The connection happens asynchronously!
    // No blocking, the actor continues running
    env.out.print("Connection initiated - waiting for async events...")
    
    // You can do other work here while connection establishes
    // The ASIO system will notify us when socket is ready!