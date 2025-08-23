#!/usr/bin/env python3
"""Simple Unix Domain Socket server for testing Pony UDS client"""

import socket
import os
import sys

SOCKET_PATH = "/tmp/test.sock"

# Clean up old socket
if os.path.exists(SOCKET_PATH):
    os.unlink(SOCKET_PATH)

# Create Unix socket
server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
server.bind(SOCKET_PATH)
server.listen(1)

print(f"🔥 UDS Test Server listening on {SOCKET_PATH}")
print("Waiting for Pony client connection...")

try:
    while True:
        conn, addr = server.accept()
        print("✅ Client connected!")
        
        # Receive data
        data = conn.recv(1024)
        if data:
            msg = data.decode('utf-8')
            print(f"📨 Received: {msg}")
            
            # Echo back
            response = f"Echo: {msg}"
            conn.send(response.encode('utf-8'))
            print(f"📤 Sent: {response}")
        
        conn.close()
        print("👋 Connection closed\n")
        
except KeyboardInterrupt:
    print("\nShutting down server...")
finally:
    server.close()
    if os.path.exists(SOCKET_PATH):
        os.unlink(SOCKET_PATH)