# Makefile for ccswitch

# Variable definitions
BINARY_NAME=ccswitch
BINARY_PATH=./bin/$(BINARY_NAME)
VERSION=$(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")
COMMIT=$(shell git rev-parse HEAD 2>/dev/null || echo "unknown")
BUILD_DATE=$(shell date +%Y-%m-%d)
LDFLAGS=-X main.version=$(VERSION) -X main.commit=$(COMMIT) -X main.date=$(BUILD_DATE) -X ccswitch/cmd.version=$(VERSION) -X ccswitch/cmd.commit=$(COMMIT) -X ccswitch/cmd.date=$(BUILD_DATE) -s -w

# Default target
.PHONY: all
all: clean build

# Build
.PHONY: build
build:
	@echo "Building $(BINARY_NAME) v$(VERSION)..."
	@mkdir -p bin
	go build -ldflags "$(LDFLAGS)" -o $(BINARY_PATH) .
	@echo "Build completed: $(BINARY_PATH)"

# Clean
.PHONY: clean
clean:
	@echo "Cleaning build files..."
	rm -rf bin/
	@echo "Clean completed!"

# Test
.PHONY: test
test:
	@echo "Running tests..."
	go test -v ./...

# Code formatting
.PHONY: fmt
fmt:
	@echo "Formatting code..."
	go fmt ./...
	@echo "Code formatting completed!"

# Code checking
.PHONY: lint
lint:
	@echo "Code checking..."
	golangci-lint run 2>/dev/null || echo "Warning: golangci-lint not installed, skipping code check"

# Build multiple platforms (Unix systems only)
.PHONY: build-all
build-all:
	@echo "Building multi-platform Unix versions v$(VERSION)..."
	@mkdir -p bin
	@echo "Building macOS Intel..."
	GOOS=darwin GOARCH=amd64 go build -ldflags "$(LDFLAGS)" -o bin/$(BINARY_NAME)-darwin-amd64 .
	@echo "Building macOS Apple Silicon..."
	GOOS=darwin GOARCH=arm64 go build -ldflags "$(LDFLAGS)" -o bin/$(BINARY_NAME)-darwin-arm64 .
	@echo "Building Linux x86_64..."
	GOOS=linux GOARCH=amd64 go build -ldflags "$(LDFLAGS)" -o bin/$(BINARY_NAME)-linux-amd64 .
	@echo "Building Linux ARM64..."
	GOOS=linux GOARCH=arm64 go build -ldflags "$(LDFLAGS)" -o bin/$(BINARY_NAME)-linux-arm64 .
	@echo "Unix multi-platform build completed!"

# Quick demo
.PHONY: demo
demo: build
	@echo "Demo $(BINARY_NAME) functionality..."
	@echo "Version info:"
	./$(BINARY_PATH) --version
	@echo "Help info:"
	./$(BINARY_PATH) --help
	@echo "Switch to CC configuration:"
	./$(BINARY_PATH) cc
	@echo "Display current configuration:"
	./$(BINARY_PATH) show

# Development mode
.PHONY: dev
dev:
	@echo "Development mode running..."
	go run . --help

# Dependency management
.PHONY: deps
deps:
	@echo "Organizing dependencies..."
	go mod tidy
	go mod download
	@echo "Dependencies organized!"

# Installation (recommend using dedicated installation script)
.PHONY: install
install:
	@echo "💡 Recommend using installation script: ./install.sh"
	@echo "Or use: sudo make install-local"
	@echo ""
	@echo "Local installation to /usr/local/bin..."
	sudo cp $(BINARY_PATH) /usr/local/bin/$(BINARY_NAME)
	@echo "Installation completed!"

# Local installation (internal use)
.PHONY: install-local
install-local: build
	sudo cp $(BINARY_PATH) /usr/local/bin/$(BINARY_NAME)

# Release preparation
.PHONY: release
release: clean build-all
	@echo "📦 Release files prepared"
	@ls -la bin/

# Create release packages
.PHONY: package
package: build-all
	@echo "📦 Creating release packages..."
	@mkdir -p dist
	@rm -rf dist/*

	@echo "Creating macOS Intel package..."
	@mkdir -p dist/ccswitch-v$(VERSION)-darwin-amd64
	@cp bin/ccswitch-darwin-amd64 dist/ccswitch-v$(VERSION)-darwin-amd64/ccswitch
	@cp README.md dist/ccswitch-v$(VERSION)-darwin-amd64/
	@cp install.sh dist/ccswitch-v$(VERSION)-darwin-amd64/
	@cd dist && tar -czf ccswitch-v$(VERSION)-darwin-amd64.tar.gz ccswitch-v$(VERSION)-darwin-amd64/

	@echo "Creating macOS Apple Silicon package..."
	@mkdir -p dist/ccswitch-v$(VERSION)-darwin-arm64
	@cp bin/ccswitch-darwin-arm64 dist/ccswitch-v$(VERSION)-darwin-arm64/ccswitch
	@cp README.md dist/ccswitch-v$(VERSION)-darwin-arm64/
	@cp install.sh dist/ccswitch-v$(VERSION)-darwin-arm64/
	@cd dist && tar -czf ccswitch-v$(VERSION)-darwin-arm64.tar.gz ccswitch-v$(VERSION)-darwin-arm64/

	@echo "Creating Linux x86_64 package..."
	@mkdir -p dist/ccswitch-v$(VERSION)-linux-amd64
	@cp bin/ccswitch-linux-amd64 dist/ccswitch-v$(VERSION)-linux-amd64/ccswitch
	@cp README.md dist/ccswitch-v$(VERSION)-linux-amd64/
	@cp install.sh dist/ccswitch-v$(VERSION)-linux-amd64/
	@cd dist && tar -czf ccswitch-v$(VERSION)-linux-amd64.tar.gz ccswitch-v$(VERSION)-linux-amd64/

	@echo "Creating Linux ARM64 package..."
	@mkdir -p dist/ccswitch-v$(VERSION)-linux-arm64
	@cp bin/ccswitch-linux-arm64 dist/ccswitch-v$(VERSION)-linux-arm64/ccswitch
	@cp README.md dist/ccswitch-v$(VERSION)-linux-arm64/
	@cp install.sh dist/ccswitch-v$(VERSION)-linux-arm64/
	@cd dist && tar -czf ccswitch-v$(VERSION)-linux-arm64.tar.gz ccswitch-v$(VERSION)-linux-arm64/

	
	@echo "Cleaning up temporary directories..."
	@rm -rf dist/ccswitch-v$(VERSION)-*

	@echo "📦 All Unix packages created successfully!"
	@ls -la dist/*.tar.gz 2>/dev/null || echo "No packages found"

# Generate checksums
.PHONY: checksums
checksums: package
	@echo "🔐 Generating checksums..."
	@cd dist && \
	sha256sum *.tar.gz 2>/dev/null > checksums.txt && \
	echo "✅ Checksums generated: dist/checksums.txt" && \
	cat checksums.txt

# Full release build
.PHONY: full-release
full-release: clean package checksums
	@echo "🎉 Full release build completed!"
	@echo "📁 Distribution files:"
	@ls -la dist/
	@echo ""
	@echo "📋 Package contents:"
	@echo "  - Binary executables for all platforms"
	@echo "  - README.md documentation"
	@echo "  - install.sh installation script"
	@echo "  - checksums.txt for integrity verification"

# Show help
.PHONY: help
help:
	@echo "CCswitch Build Tool"
	@echo ""
	@echo "Main commands:"
	@echo "  make build     - Build binary file"
	@echo "  make demo      - Demo functionality"
	@echo "  make dev       - Development mode"
	@echo "  make clean     - Clean build files"
	@echo ""
	@echo "Development tools:"
	@echo "  make fmt       - Format code"
	@echo "  make lint      - Code checking"
	@echo "  make test      - Run tests"
	@echo "  make deps      - Organize dependencies"
	@echo ""
	@echo "Release build:"
	@echo "  make build-all     - Build multi-platform versions"
	@echo "  make release       - Release preparation"
	@echo "  make package       - Create release packages"
	@echo "  make checksums     - Generate checksums"
	@echo "  make full-release  - Complete release build with packages and checksums"
	@echo ""
	@echo "Installation methods:"
	@echo "  ./install.sh    - Recommended installation method"
	@echo "  make install    - Local installation"