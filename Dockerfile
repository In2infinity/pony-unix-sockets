# Pony UDS Library - Docker Image
# Zero-setup environment for testing and development

FROM ubuntu:22.04

# Metadata
LABEL maintainer="Colin Power"
LABEL description="Pony Unix Domain Sockets Library - Ready to use"
LABEL version="1.0.0"

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc \
    g++ \
    make \
    curl \
    wget \
    git \
    python3 \
    python3-pip \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Pony compiler
RUN sh -c "$(curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/ponylang/ponyup/latest-release/ponyup-init.sh)" \
    && echo 'export PATH=$HOME/.local/share/ponyup/bin:$PATH' >> ~/.bashrc

# Set working directory
WORKDIR /pony-uds

# Copy library files
COPY uds/ ./uds/
COPY examples/ ./examples/
COPY test_server.py test_c_server.c ./
COPY quickstart.sh Makefile README.md ./

# Make scripts executable
RUN chmod +x quickstart.sh

# Build everything
ENV PATH=/root/.local/share/ponyup/bin:$PATH
RUN make demos

# Create welcome script
RUN echo '#!/bin/bash' > /welcome.sh && \
    echo 'echo "🔥 ============================================= 🔥"' >> /welcome.sh && \
    echo 'echo "   PONY UNIX DOMAIN SOCKETS LIBRARY"' >> /welcome.sh && \
    echo 'echo "   Docker Environment Ready!"' >> /welcome.sh && \
    echo 'echo "🔥 ============================================= 🔥"' >> /welcome.sh && \
    echo 'echo ""' >> /welcome.sh && \
    echo 'echo "Quick commands:"' >> /welcome.sh && \
    echo 'echo "  ./quickstart.sh  - Run all demos"' >> /welcome.sh && \
    echo 'echo "  make test        - Run test suite"' >> /welcome.sh && \
    echo 'echo "  make help        - Show all commands"' >> /welcome.sh && \
    echo 'echo ""' >> /welcome.sh && \
    echo 'echo "Demo binaries in demos/ directory:"' >> /welcome.sh && \
    echo 'ls -la demos/' >> /welcome.sh && \
    echo 'echo ""' >> /welcome.sh && \
    chmod +x /welcome.sh

# Default command
CMD ["/bin/bash", "-c", "/welcome.sh && /bin/bash"]