#!/bin/bash
# 🔥 Pony UDS Release Packaging Script
# Creates release packages for GitHub

VERSION="1.0.0"
RELEASE_DIR="release-$VERSION"

echo "🔥 ============================================= 🔥"
echo "   PONY UDS LIBRARY - RELEASE PACKAGER"
echo "   Version: $VERSION"
echo "🔥 ============================================= 🔥"
echo ""

# Clean old releases
rm -rf $RELEASE_DIR
mkdir -p $RELEASE_DIR

# Build everything
echo "🔨 Building all components..."
make clean
make demos

# Create source package
echo "📦 Creating source package..."
tar -czf $RELEASE_DIR/pony-uds-$VERSION-source.tar.gz \
    --exclude='.git' \
    --exclude='release-*' \
    --exclude='*.o' \
    uds/ \
    examples/ \
    docs/ \
    test_*.py \
    test_*.c \
    Makefile \
    README.md \
    LICENSE \
    quickstart.sh \
    Dockerfile

# Create binaries package
echo "📦 Creating binaries package..."
tar -czf $RELEASE_DIR/pony-uds-$VERSION-binaries.tar.gz \
    demos/ \
    README.md \
    quickstart.sh

# Create Docker image
echo "🐳 Building Docker image..."
docker build -t pony-uds:$VERSION .
docker save pony-uds:$VERSION | gzip > $RELEASE_DIR/pony-uds-$VERSION-docker.tar.gz

# Create checksums
echo "🔐 Generating checksums..."
cd $RELEASE_DIR
sha256sum *.tar.gz > SHA256SUMS
cd ..

# Create release notes
echo "📝 Creating release notes..."
cat > $RELEASE_DIR/RELEASE_NOTES.md << EOF
# Pony UDS Library v$VERSION

## 🎉 World's First Unix Domain Socket Library for Pony!

### Features
- ✅ 100% functional client and server
- ✅ Full bidirectional communication
- ✅ Cross-language support (Python, C, etc.)
- ✅ ASIO integration for non-blocking I/O
- ✅ Production-ready with error handling

### Quick Start
\`\`\`bash
# Using binaries
tar -xzf pony-uds-$VERSION-binaries.tar.gz
cd demos
./pony_server &
./expert_test

# Using Docker
docker load < pony-uds-$VERSION-docker.tar.gz
docker run -it pony-uds:$VERSION
\`\`\`

### What's Included
- **Source Package**: Complete source code and examples
- **Binaries Package**: Pre-built demos for immediate testing
- **Docker Image**: Zero-setup environment

### Contributors
- Colin Power - Project Creator
- Phoenix AI - Implementation
- Sean T Allen - Pony Community Guidance

### Links
- [Documentation](https://github.com/In2infinity/pony-unix-sockets/blob/main/README.md)
- [API Reference](https://github.com/In2infinity/pony-unix-sockets/blob/main/docs/API.md)
- [Examples](https://github.com/In2infinity/pony-unix-sockets/tree/main/examples)
EOF

echo ""
echo "✅ Release packages created in $RELEASE_DIR/"
echo ""
ls -lh $RELEASE_DIR/
echo ""
echo "📤 Ready to upload to GitHub releases!"