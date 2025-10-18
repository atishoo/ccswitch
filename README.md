# CCswitch - Dynamic Configuration Switching Tool

A flexible Claude configuration switching tool that supports dynamic configuration environments, making configuration management simpler.

## ✨ Core Features

- 🎯 **Dynamic Configuration**: Support any configuration name, not limited to presets
- 🚀 **One-Click Switching**: `ccswitch <config_name>` quickly switch environments
- 🛠️ **Custom Configuration**: Use `init` to create completely custom configuration templates
- 📁 **Pure External Drive**: Configuration files are fully transparent, user has complete control
- 🧹 **Clean No Backup**: Directly overwrite configurations, no redundant backup files
- 📦 **Multi-Platform Support**: Support macOS and Linux (Unix systems)

## 🚀 Quick Start

### One-Click Installation

```bash
curl -sSL https://raw.githubusercontent.com/atishoo/cc-switch/main/install.sh | bash
```

Or use local installation:

```bash
# Clone project
git clone https://github.com/atishoo/cc-switch.git
cd cc-switch

# One-click installation
./install.sh
```

### Immediate Use

```bash
# View help
ccswitch

# Create configuration environments
ccswitch cc init     # CC configuration (proxy)
ccswitch glm init    # GLM configuration (ZhipuAI)

# Switch configurations
ccswitch cc          # CC configuration (proxy)
ccswitch glm         # GLM configuration (ZhipuAI)

# View current configuration
ccswitch show
```

## 📋 Installation Methods

### Method 1: Installation Script (Recommended)

```bash
# Online installation
curl -sSL https://raw.githubusercontent.com/atishoo/cc-switch/main/install.sh | bash

# Local installation
./install.sh          # Install to user directory
./install.sh -l        # Use local source code
sudo ./install.sh     # Install to system directory
```

### Method 2: Make Build

```bash
# Build and local installation
make install

# Build only
make build
```

### Method 3: Source Code Build

```bash
go build -o ccswitch .
sudo cp ccswitch /usr/local/bin/
```

## 🎯 Usage

### Basic Commands

```bash
# Dynamic configuration switching
ccswitch <config_name>        # Switch to specified configuration
ccswitch cc             # Switch to CC configuration (proxy)
ccswitch glm            # Switch to GLM configuration (ZhipuAI)

# Configuration management
ccswitch <config_name> init   # Initialize configuration template
ccswitch show           # Display current configuration
ccswitch check          # Validate configuration file
ccswitch path           # Display configuration file path

# Help information
ccswitch --help         # Display help
ccswitch --version      # Display version information
```

### Configuration Examples

```bash
# Create CC and GLM configurations
ccswitch cc init        # Create CC configuration (proxy)
ccswitch glm init       # Create GLM configuration (ZhipuAI)

# Edit configuration files
vim ~/.claude/ccswitch-cc.tmp
vim ~/.claude/ccswitch-glm.tmp

# Switch configurations
ccswitch cc             # Switch to CC configuration (proxy)
ccswitch glm            # Switch to GLM configuration (ZhipuAI)
```

## ⚙️ Configuration Files

### Configuration File Locations

```
~/.claude/
├── settings.json                    # Main configuration file
├── ccswitch-cc.tmp                # CC configuration template
├── ccswitch-glm.tmp               # GLM configuration template
└── ccswitch-<config_name>.tmp     # Custom configuration template
```

### Configuration File Format

```json
{
  "env": {
    "KEY1": "value1",
    "KEY2": "value2",
    "KEY3": "value3"
  }
}
```

### Common Configuration Templates

#### CC Configuration (Proxy Mode)
```json
{
  "env": {
    "http_proxy": "http://127.0.0.1:7897",
    "https_proxy": "http://127.0.0.1:7897",
    "all_proxy": "socks5://127.0.0.1:7897",
    "API_TIMEOUT_MS": "3000000"
  }
}
```

#### GLM Configuration (ZhipuAI)
```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "your-auth-token-here",
    "ANTHROPIC_BASE_URL": "https://open.bigmodel.cn/api/anthropic",
    "API_TIMEOUT_MS": "3000000",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1"
  }
}
```


## 🔧 Advanced Features

### Configuration Customization

1. **Create custom configuration**:
   ```bash
   ccswitch myenv init
   ```

2. **Edit configuration file**:
   ```bash
   vim ~/.claude/ccswitch-myenv.tmp
   ```

3. **Apply configuration**:
   ```bash
   ccswitch myenv
   ```

### Configuration Management Best Practices

- **Configuration Isolation**: Create independent configurations for different services or APIs
- **Configuration Sharing**: Can directly share `.tmp` configuration files with team members
- **Version Control**: Include configuration templates in version control system
- **Sensitive Information**: Sensitive configurations recommend using environment variables or key management

## 🛠️ Development Guide

### Project Structure

```
ccswitch/
├── main.go              # Main program entry
├── go.mod               # Go module file
├── Makefile             # Build script
├── install.sh           # Installation script
├── README.md            # Project documentation
├── cmd/
│   └── root.go          # Command line processing
└── config/
    └── manager.go       # Configuration manager
```

### Development Commands

```bash
# Development mode
make dev

# Build project
make build

# Demo functionality
make demo

# Code formatting
make fmt

# Code checking
make lint

# Run tests
make test

# Multi-platform build
make build-all

# Clean build files
make clean
```

### Local Testing

```bash
# Quick test functionality
make demo

# Manual testing
make build
./bin/ccswitch --help
./bin/ccswitch cc
./bin/ccswitch glm
./bin/ccswitch show
```

## ❓ Frequently Asked Questions

### Q: How to switch to a specific configuration?
A: Use `ccswitch <config_name>` command, for example `ccswitch dev`

### Q: How to create a new configuration environment?
A: Use `ccswitch <config_name> init` command to create an empty configuration template

### Q: Where are the configuration files?
A: Main configuration file is located at `~/.claude/settings.json`, configuration templates are located at `~/.claude/ccswitch-*.tmp`

### Q: How to edit configurations?
A: Directly edit the corresponding configuration template files, then switch configurations

### Q: Which platforms does the tool support?
A: Supports macOS and Linux (Unix systems)

### Q: What to do if configuration file format is wrong?
A: Use `ccswitch check` to validate configuration file format

## 🤝 Contributing

Welcome to submit Issues and Pull Requests!

1. Fork the project
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📄 License

MIT License

---

**💡 Tip**: Use `ccswitch` to view complete help information, or visit project Wiki for more detailed documentation.