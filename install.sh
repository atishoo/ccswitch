#!/bin/bash

# CCswitch Installation Script
# Supports Linux and macOS platforms

set -e

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Variable definitions
PROGRAM_NAME="ccswitch"
VERSION="1.0.0"
INSTALL_DIR="/usr/local/bin"
FALLBACK_INSTALL_DIR="$HOME/.local/bin"
REPO_URL="https://github.com/user/ccswitch.git"
TEMP_DIR="/tmp/ccswitch-install"

# Help information
show_help() {
    echo -e "${BLUE}CCswitch Installation Script${NC}"
    echo
    echo "Usage: $0 [options]"
    echo
    echo "Options:"
    echo "  -h, --help          Show this help information"
    echo "  -u, --uninstall     Uninstall CCswitch"
    echo "  -d, --dir DIR       Specify installation directory (default: $INSTALL_DIR)"
    echo "  -l, --local         Use local source code installation"
    echo "  -v, --verbose       Verbose output"
    echo "  --skip-deps         Skip dependency checks"
    echo
    echo "Examples:"
    echo "  $0                  # Default installation"
    echo "  $0 -d ~/.local/bin  # Install to user directory"
    echo "  $0 -l               # Local source code installation"
    echo "  $0 -u               # Uninstall"
}

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_verbose() {
    if [[ "$VERBOSE" == "true" ]]; then
        echo -e "${PURPLE}[VERBOSE]${NC} $1"
    fi
}

# 检测系统
detect_system() {
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    ARCH=$(uname -m)

    case $OS in
        darwin)
            OS="macos"
            ;;
        linux)
            OS="linux"
            ;;
        *)
            log_error "Unsupported system: $OS"
            exit 1
            ;;
    esac

    case $ARCH in
        x86_64)
            ARCH="amd64"
            ;;
        arm64|aarch64)
            ARCH="arm64"
            ;;
        *)
            log_error "Unsupported architecture: $ARCH"
            exit 1
            ;;
    esac

    log_verbose "检测到系统: $OS/$ARCH"
}

# 检查依赖
check_dependencies() {
    if [[ "$SKIP_DEPS" == "true" ]]; then
        log_info "跳过依赖检查"
        return 0
    fi

    log_info "检查系统依赖..."

    # 检查 Go
    if ! command -v go &> /dev/null; then
        log_error "Go 编译器未安装"

        if [[ "$OS" == "macos" ]]; then
            echo -e "${CYAN}安装建议:${NC}"
            echo "  brew install go"
        elif [[ "$OS" == "linux" ]]; then
            echo -e "${CYAN}安装建议:${NC}"
            echo "  Ubuntu/Debian: sudo apt install golang-go"
            echo "  CentOS/RHEL: sudo yum install golang"
            echo "  Arch Linux: sudo pacman -S go"
        fi
        exit 1
    fi

    GO_VERSION=$(go version | awk '{print $3}' | sed 's/go//')
    log_success "Go 版本: $GO_VERSION"

    # 检查 Git
    if ! command -v git &> /dev/null; then
        log_error "Git 未安装"
        exit 1
    fi

    log_success "依赖检查通过"
}

# 创建临时目录
create_temp_dir() {
    log_verbose "创建临时目录: $TEMP_DIR"
    rm -rf "$TEMP_DIR"
    mkdir -p "$TEMP_DIR"
}

# 清理临时目录
cleanup_temp_dir() {
    log_verbose "清理临时目录: $TEMP_DIR"
    rm -rf "$TEMP_DIR"
}

# 下载源码
download_source() {
    log_info "下载源码..."

    if [[ "$LOCAL_INSTALL" == "true" ]]; then
        log_info "使用本地源码"
        cp -r "$(pwd)" "$TEMP_DIR/$PROGRAM_NAME"
    else
        git clone "$REPO_URL" "$TEMP_DIR/$PROGRAM_NAME"
    fi

    cd "$TEMP_DIR/$PROGRAM_NAME"

    log_success "源码下载完成"
}

# 构建程序
build_program() {
    log_info "构建 $PROGRAM_NAME..."

    # 设置构建信息
    BUILD_DATE=$(date +%Y-%m-%d)
    COMMIT=$(git rev-parse HEAD 2>/dev/null || echo "unknown")

    # 构建二进制文件
    go build -ldflags "-X main.version=$VERSION -X main.commit=$COMMIT -X main.date=$BUILD_DATE -s -w" -o "$PROGRAM_NAME" .

    if [[ $? -eq 0 ]]; then
        log_success "构建完成"
    else
        log_error "构建失败"
        exit 1
    fi
}

# 检查安装目录
check_install_dir() {
    log_info "检查安装目录: $INSTALL_DIR"

    # 检查目录是否存在
    if [[ ! -d "$INSTALL_DIR" ]]; then
        log_info "创建安装目录: $INSTALL_DIR"
        mkdir -p "$INSTALL_DIR"
    fi

    # 检查写入权限
    if [[ ! -w "$INSTALL_DIR" ]]; then
        log_warning "没有写入权限: $INSTALL_DIR"
        log_info "尝试使用备用目录: $FALLBACK_INSTALL_DIR"

        INSTALL_DIR="$FALLBACK_INSTALL_DIR"
        mkdir -p "$INSTALL_DIR"

        if [[ ! -w "$INSTALL_DIR" ]]; then
            log_error "没有安装目录的写入权限"
            exit 1
        fi
    fi
}

# 安装程序
install_program() {
    log_info "安装程序到: $INSTALL_DIR/$PROGRAM_NAME"

    # 复制二进制文件
    cp "$PROGRAM_NAME" "$INSTALL_DIR/$PROGRAM_NAME"
    chmod +x "$INSTALL_DIR/$PROGRAM_NAME"

    log_success "程序安装完成"
}

# 初始化配置
init_config() {
    log_info "初始化配置..."

    # 运行程序一次来自动创建配置文件
    if "$INSTALL_DIR/$PROGRAM_NAME" &>/dev/null; then
        log_success "配置文件初始化完成"
    else
        log_warning "配置文件初始化失败，请手动运行: $PROGRAM_NAME"
    fi
}

# 验证安装
verify_installation() {
    log_info "验证安装..."

    if command -v "$PROGRAM_NAME" &> /dev/null; then
        INSTALLED_VERSION=$("$INSTALL_DIR/$PROGRAM_NAME" --version 2>/dev/null || echo "unknown")
        log_success "安装验证成功"
        log_info "版本: $INSTALLED_VERSION"
        log_info "路径: $(which "$PROGRAM_NAME")"
    else
        log_warning "程序不在 PATH 中，请手动添加到 PATH"
        echo "export PATH=\"\$PATH:$INSTALL_DIR\""
    fi
}

# 卸载程序
uninstall_program() {
    log_info "卸载 $PROGRAM_NAME..."

    # 查找程序路径
    if command -v "$PROGRAM_NAME" &> /dev/null; then
        PROGRAM_PATH=$(which "$PROGRAM_NAME")

        log_info "删除程序: $PROGRAM_PATH"
        sudo rm -f "$PROGRAM_PATH" 2>/dev/null || rm -f "$PROGRAM_PATH"

        log_success "$PROGRAM_NAME 卸载完成"

        # 询问是否删除配置文件
        echo -n "${YELLOW}是否删除配置文件? (y/N): ${NC}"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            CONFIG_DIR="$HOME/.claude"
            if [[ -d "$CONFIG_DIR" ]]; then
                rm -rf "$CONFIG_DIR"
                log_success "配置文件已删除"
            fi
        fi
    else
        log_warning "未找到 $PROGRAM_NAME，可能已经卸载"
    fi
}

# 显示安装后信息
show_post_install_info() {
    echo
    echo -e "${GREEN}🎉 CCswitch 安装完成!${NC}"
    echo
    echo -e "${CYAN}快速开始:${NC}"
    echo "  $PROGRAM_NAME          # 显示使用说明"
    echo "  $PROGRAM_NAME cc       # 切换到 CC 配置"
    echo "  $PROGRAM_NAME glm      # 切换到 GLM 配置"
    echo "  $PROGRAM_NAME show     # 显示当前配置"
    echo
    echo -e "${CYAN}配置文件位置:${NC}"
    echo "  ~/.claude/setting.json           # 主配置文件"
    echo "  ~/.claude/ccswitch-cc.tmp        # CC 配置模板"
    echo "  ~/.claude/ccswitch-glm.tmp       # GLM 配置模板"
    echo
    echo -e "${CYAN}获取帮助:${NC}"
    echo "  $PROGRAM_NAME --help"
    echo
    if [[ "$INSTALL_DIR" != "/usr/local/bin" ]]; then
        echo -e "${YELLOW}注意: 请确保 $INSTALL_DIR 在您的 PATH 中${NC}"
        echo "  export PATH=\"\$PATH:$INSTALL_DIR\""
    fi
}

# 主函数
main() {
    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -u|--uninstall)
                UNINSTALL=true
                shift
                ;;
            -d|--dir)
                INSTALL_DIR="$2"
                shift 2
                ;;
            -l|--local)
                LOCAL_INSTALL=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            --skip-deps)
                SKIP_DEPS=true
                shift
                ;;
            *)
                log_error "未知参数: $1"
                show_help
                exit 1
                ;;
        esac
    done

    # 显示安装信息
    echo -e "${BLUE}=== CCswitch 安装脚本 ===${NC}"
    echo -e "${BLUE}版本: $VERSION${NC}"
    echo

    # 卸载模式
    if [[ "$UNINSTALL" == "true" ]]; then
        uninstall_program
        exit 0
    fi

    # 安装流程
    trap cleanup_temp_dir EXIT
    create_temp_dir
    detect_system

    if [[ "$LOCAL_INSTALL" != "true" ]]; then
        check_dependencies
    fi

    download_source
    build_program
    check_install_dir
    install_program
    init_config
    verify_installation
    show_post_install_info

    echo
    log_success "安装完成! 感谢使用 CCswitch 🚀"
}

# 执行主函数
main "$@"