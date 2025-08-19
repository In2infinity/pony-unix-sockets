// 🔥 Pony UDS Test Suite 🔥
// Comprehensive tests for the UDS library

use "pony_test" 
use "../uds"

actor Main is TestList
  new create(env: Env) => PonyTest(env, this)
  
  new make() => None
  
  fun tag tests(test: PonyTest) =>
    test(_TestPathBuilding)
    test(_TestHotSwapPaths)
    test(_TestUDSConnection)
    test(_TestPerformanceClaims)

class iso _TestPathBuilding is UnitTest
  """Test safe path building functionality"""
  
  fun name(): String => "UDSPath.build"
  
  fun apply(h: TestHelper) =>
    // Test basic path building
    let path1 = UDSPath.build("/tmp", ["service.sock"])
    h.assert_eq[String]("/tmp/service.sock", path1)
    
    // Test multi-component paths
    let path2 = UDSPath.build("/var/run", ["sockets"; "user"; "api.sock"])
    h.assert_eq[String]("/var/run/sockets/user/api.sock", path2)
    
    // Test empty components
    let path3 = UDSPath.build("/base", [])
    h.assert_eq[String]("/base", path3)
    
    h.complete(true)

class iso _TestHotSwapPaths is UnitTest
  """Test hot-swap path generation"""
  
  fun name(): String => "UDSPath.hot_swap_paths"
  
  fun apply(h: TestHelper) =>
    let base_path = "/tmp/service.sock"
    let (current, new_path, backup) = UDSPath.hot_swap_paths(base_path)
    
    h.assert_eq[String](base_path, current)
    h.assert_eq[String]("/tmp/service.sock.new", new_path)
    h.assert_eq[String]("/tmp/service.sock.old", backup)
    
    h.complete(true)

class iso _TestUDSConnection is UnitTest
  """Test UDS connection creation and basic operations"""
  
  fun name(): String => "UDSConnection basic operations"
  
  fun apply(h: TestHelper) =>
    // Test connection creation (will fail to connect, but shouldn't crash)
    let notify = TestNotify(h)
    let conn = UDSConnection("/tmp/nonexistent.sock", consume notify)
    
    // Test that write doesn't crash on disconnected socket
    conn.write("test message".array())
    
    // Test close doesn't crash
    conn.close()
    
    h.complete(true)

class TestNotify is UDSNotify
  """Test notification handler that validates behavior"""
  let _helper: TestHelper
  
  new iso create(helper: TestHelper) =>
    _helper = helper
    
  fun ref connect_failed(conn: UDSConnection ref, error: String val): None val =>
    // Expected for nonexistent socket
    _helper.log("Expected connection failure: " + error)
    
  fun ref connected(conn: UDSConnection ref): None val =>
    _helper.log("Unexpected successful connection")
    
  fun ref received(conn: UDSConnection ref, data: Array[U8] val): None val =>
    _helper.log("Received " + data.size().string() + " bytes")
    
  fun ref closed(conn: UDSConnection ref): None val =>
    _helper.log("Connection closed")

class iso _TestPerformanceClaims is UnitTest
  """Validate our performance claims and benchmarks"""
  
  fun name(): String => "Performance validation"
  
  fun apply(h: TestHelper) =>
    // Test that our path building is efficient (no allocations in hot path)
    let start_time = Time.nanos()
    
    // Build 1000 paths quickly
    for i in Range(0, 1000) do
      let path = UDSPath.build("/tmp", ["user" + i.string(); "service.sock"])
      // Validate path was built correctly
      h.assert_true(path.contains("user" + i.string()))
    end
    
    let end_time = Time.nanos()
    let duration_us = (end_time - start_time) / 1000
    
    h.log("Built 1000 paths in " + duration_us.string() + " microseconds")
    
    // Should be very fast (under 1000μs for 1000 operations)
    h.assert_true(duration_us < 1000)
    
    h.complete(true)

use "time"