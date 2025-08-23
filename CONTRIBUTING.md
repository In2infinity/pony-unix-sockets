# Contributing to Pony UDS Library

Thank you for your interest in contributing! This library is a community effort and we welcome all contributions.

## How to Contribute

### Reporting Issues
- Check if the issue already exists
- Provide a clear description and minimal reproduction case
- Include your environment details (OS, Pony version)

### Submitting Pull Requests
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-improvement`)
3. Make your changes with clear commit messages
4. Add tests for new functionality
5. Ensure all tests pass (`make test`)
6. Submit a pull request with a clear description

### Code Style
- Follow existing Pony conventions
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions focused and small

### Testing
- All new features must include tests
- Run `make test` before submitting
- Test cross-platform if possible

## Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/pony-unix-sockets.git
cd pony-unix-sockets

# Build and test
make all
make test
```

## Community

- Be respectful and constructive
- Help others when you can
- Ask questions - we're here to help!

## Acknowledgments

Special thanks to:
- Sean T Allen and the Pony core team for guidance
- All contributors who help improve this library
- The Pony community for testing and feedback

## License

By contributing, you agree that your contributions will be licensed under the same BSD 2-Clause License that covers this project.