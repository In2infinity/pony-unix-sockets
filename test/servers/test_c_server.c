#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

int main() {
    printf("🔥 C Unix Socket Server Test\n");
    
    // Clean up old socket
    unlink("/tmp/c_test.sock");
    
    int server_fd = socket(AF_UNIX, SOCK_STREAM, 0);
    if (server_fd < 0) {
        perror("socket failed");
        return 1;
    }
    
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    strcpy(addr.sun_path, "/tmp/c_test.sock");
    
    if (bind(server_fd, (struct sockaddr*)&addr, sizeof(addr)) < 0) {
        perror("bind failed");
        return 1;
    }
    
    if (listen(server_fd, 1) < 0) {
        perror("listen failed");
        return 1;
    }
    
    printf("✅ C server listening on /tmp/c_test.sock\n");
    printf("Waiting for Pony client...\n");
    
    int client_fd = accept(server_fd, NULL, NULL);
    if (client_fd < 0) {
        perror("accept failed");
        return 1;
    }
    
    printf("✅ Pony client connected!\n");
    
    char buffer[1024] = {0};
    int bytes = recv(client_fd, buffer, 1024, 0);
    if (bytes > 0) {
        printf("📨 Received from Pony: %s\n", buffer);
        
        // Echo back with C prefix
        char response[1024];
        snprintf(response, 1024, "C Echo: %s", buffer);
        send(client_fd, response, strlen(response), 0);
        printf("📤 Sent to Pony: %s\n", response);
    }
    
    close(client_fd);
    close(server_fd);
    unlink("/tmp/c_test.sock");
    
    printf("✅ C server test complete!\n");
    return 0;
}