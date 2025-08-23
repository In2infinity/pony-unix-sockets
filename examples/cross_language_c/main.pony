// 🔥 TEST PONY → C BRIDGE 🔥
// Tests Unix socket communication with C server

use "../../uds"

actor Main
  new create(env: Env) =>
    env.out.print("🔥 TESTING PONY → C BRIDGE")
    env.out.print("Connecting to C server at /tmp/c_test.sock...")
    
    let notify = object iso is UDSNotify
      let _env: Env = env
      
      fun ref connected(conn: UDSConnection ref) =>
        _env.out.print("✅ Connected to C server!")
        let msg = "Hello from Pony to C!"
        _env.out.print("📤 Sending: " + msg)
        conn.write(msg.array())
      
      fun ref received(conn: UDSConnection ref, data: Array[U8] val) =>
        let response = String.from_array(data)
        _env.out.print("📨 Received from C: " + response)
        _env.out.print("🎉 PONY → C BRIDGE SUCCESS!")
        conn.close()
      
      fun ref connect_failed(conn: UDSConnection ref, reason: String) =>
        _env.out.print("❌ Failed to connect to C server: " + reason)
      
      fun ref closed(conn: UDSConnection ref) =>
        _env.out.print("✅ Pony → C test complete!")
    end
    
    let conn = UDSConnection("/tmp/c_test.sock", consume notify)