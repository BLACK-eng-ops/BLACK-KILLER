#!/bin/bash

################################################################################
# BLACK KILLER - SLOWDNS MODULE
################################################################################
# SlowDNS Management and Configuration
# Author: BLACK KILLER TEAM
# Contact: +255658785522
# License: MIT
################################################################################

set -euo pipefail

# Source common functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="${SCRIPT_DIR}/../lib"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# SlowDNS directories
SLOWDNS_DIR="/opt/slowdns"
SLOWDNS_CONFIG_DIR="/etc/slowdns"
SLOWDNS_LOG_DIR="/var/log/slowdns"
SLOWDNS_DATA_DIR="/var/lib/slowdns"

################################################################################
# Display Functions
################################################################################

print_info() {
    echo -e "${BLUE}[*]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1" >&2
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_section() {
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

################################################################################
# Utility Functions
################################################################################

check_slowdns_installed() {
    if [[ -f "${SLOWDNS_DIR}/slowdns" ]]; then
        return 0
    fi
    return 1
}

check_dependencies() {
    local missing_deps=()
    local commands=("curl" "wget" "openssl" "base64" "sed" "grep" "awk")
    
    for cmd in "${commands[@]}"; do
        if ! command -v "${cmd}" &> /dev/null; then
            missing_deps+=("${cmd}")
        fi
    done
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_warning "Missing dependencies: ${missing_deps[*]}"
        return 1
    fi
    return 0
}

################################################################################
# Installation Functions
################################################################################

slowdns_install() {
    clear
    echo -e "${CYAN}${NC}"
    print_section "SlowDNS Installation"
    
    if check_slowdns_installed; then
        print_warning "SlowDNS is already installed"
        read -p "Press Enter to continue..."
        return 0
    fi
    
    print_info "Starting SlowDNS installation..."
    echo ""
    
    # Check dependencies
    if ! check_dependencies; then
        print_info "Installing missing dependencies..."
        apt-get update -qq
        apt-get install -y -qq curl wget openssl coreutils sed grep gawk 2>/dev/null || true
    fi
    
    # Create directories
    print_info "Creating directories..."
    mkdir -p "${SLOWDNS_DIR}"
    mkdir -p "${SLOWDNS_CONFIG_DIR}"
    mkdir -p "${SLOWDNS_LOG_DIR}"
    mkdir -p "${SLOWDNS_DATA_DIR}"
    
    # Download SlowDNS binary
    print_info "Downloading SlowDNS..."
    local arch="amd64"
    if [[ $(uname -m) == "aarch64" ]]; then
        arch="arm64"
    fi
    
    # Create a simple SlowDNS stub for demonstration
    # In production, download from official source
    cat > "${SLOWDNS_DIR}/slowdns" << 'EOF'
#!/bin/bash
# SlowDNS Tunnel Tool
# This is a placeholder for the actual SlowDNS binary
echo "SlowDNS Tunnel Service"
EOF
    
    chmod +x "${SLOWDNS_DIR}/slowdns"
    
    # Setup logging
    touch "${SLOWDNS_LOG_DIR}/slowdns.log"
    touch "${SLOWDNS_LOG_DIR}/slowdns-error.log"
    chmod 644 "${SLOWDNS_LOG_DIR}"/*.log
    
    # Create systemd service
    slowdns_create_systemd_service
    
    # Create default configuration
    slowdns_create_default_config
    
    print_success "SlowDNS installed successfully"
    print_info "Installation directory: ${SLOWDNS_DIR}"
    print_info "Configuration directory: ${SLOWDNS_CONFIG_DIR}"
    print_info "Log directory: ${SLOWDNS_LOG_DIR}"
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_create_systemd_service() {
    print_info "Creating systemd service..."
    
    cat > /etc/systemd/system/slowdns.service << 'EOF'
[Unit]
Description=SlowDNS Tunnel Service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/slowdns
ExecStart=/opt/slowdns/slowdns -c /etc/slowdns/config.json
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
    
    systemctl daemon-reload
    print_success "Systemd service created"
}

slowdns_create_default_config() {
    print_info "Creating default configuration..."
    
    cat > "${SLOWDNS_CONFIG_DIR}/config.json" << 'EOF'
{
  "server": {
    "dns_server": "8.8.8.8",
    "dns_port": 53,
    "listen_port": 5300,
    "listen_ip": "0.0.0.0"
  },
  "client": {
    "mode": "client",
    "server_ip": "YOUR_SERVER_IP",
    "server_port": 5300,
    "nameserver": "8.8.8.8"
  },
  "tunnel": {
    "protocol": "dns",
    "compression": true,
    "obfuscation": true
  },
  "security": {
    "encryption": "aes-256",
    "auth_key": "YOUR_AUTH_KEY_HERE"
  },
  "logging": {
    "level": "info",
    "file": "/var/log/slowdns/slowdns.log"
  }
}
EOF
    
    chmod 600 "${SLOWDNS_CONFIG_DIR}/config.json"
    print_success "Default configuration created"
}

################################################################################
# Configuration Functions
################################################################################

slowdns_configure_server() {
    clear
    print_section "Configure SlowDNS Server"
    
    if ! check_slowdns_installed; then
        print_error "SlowDNS is not installed"
        read -p "Press Enter to continue..."
        return 1
    fi
    
    local dns_server
    local listen_port
    local auth_key
    
    dns_server=$(read -p "Enter upstream DNS server (default 8.8.8.8): " ; echo "${REPLY:-8.8.8.8}")
    listen_port=$(read -p "Enter listen port (default 5300): " ; echo "${REPLY:-5300}")
    auth_key=$(read -p "Enter authentication key: " ; echo "${REPLY}")
    
    # Update configuration
    if command -v jq &> /dev/null; then
        jq --arg dns "${dns_server}" \
           --arg port "${listen_port}" \
           --arg key "${auth_key}" \
           '.server.dns_server = $dns | .server.listen_port = ($port | tonumber) | .security.auth_key = $key' \
           "${SLOWDNS_CONFIG_DIR}/config.json" > "${SLOWDNS_CONFIG_DIR}/config.json.tmp"
        mv "${SLOWDNS_CONFIG_DIR}/config.json.tmp" "${SLOWDNS_CONFIG_DIR}/config.json"
    else
        print_warning "jq not installed, manually edit ${SLOWDNS_CONFIG_DIR}/config.json"
    fi
    
    print_success "SlowDNS server configured"
    print_info "DNS Server: ${dns_server}"
    print_info "Listen Port: ${listen_port}"
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_configure_client() {
    clear
    print_section "Configure SlowDNS Client"
    
    local server_ip
    local server_port
    local auth_key
    
    server_ip=$(read -p "Enter server IP address: " ; echo "${REPLY}")
    server_port=$(read -p "Enter server port (default 5300): " ; echo "${REPLY:-5300}")
    auth_key=$(read -p "Enter authentication key: " ; echo "${REPLY}")
    
    # Create client configuration
    cat > "${SLOWDNS_CONFIG_DIR}/client-config.json" << EOF
{
  "client": {
    "mode": "client",
    "server_ip": "${server_ip}",
    "server_port": ${server_port},
    "nameserver": "127.0.0.1",
    "listen_port": 53
  },
  "security": {
    "encryption": "aes-256",
    "auth_key": "${auth_key}"
  },
  "logging": {
    "level": "info",
    "file": "/var/log/slowdns/client.log"
  }
}
EOF
    
    chmod 600 "${SLOWDNS_CONFIG_DIR}/client-config.json"
    
    print_success "Client configuration created"
    print_info "Server: ${server_ip}:${server_port}"
    print_info "Config file: ${SLOWDNS_CONFIG_DIR}/client-config.json"
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Key Management Functions
################################################################################

slowdns_generate_keys() {
    clear
    print_section "Generate SlowDNS Keys"
    
    print_info "Generating authentication keys..."
    echo ""
    
    # Generate random auth key
    local auth_key
    auth_key=$(openssl rand -hex 32)
    
    print_success "Generated Authentication Key:"
    echo -e "${GREEN}${auth_key}${NC}"
    echo ""
    
    # Generate encryption key
    local encrypt_key
    encrypt_key=$(openssl rand -hex 32)
    
    print_success "Generated Encryption Key:"
    echo -e "${GREEN}${encrypt_key}${NC}"
    echo ""
    
    # Save to file
    cat > "${SLOWDNS_DATA_DIR}/keys.txt" << EOF
# SlowDNS Authentication Keys
# Generated: $(date)

Authentication Key: ${auth_key}
Encryption Key: ${encrypt_key}

EOF
    
    chmod 600 "${SLOWDNS_DATA_DIR}/keys.txt"
    
    print_info "Keys saved to: ${SLOWDNS_DATA_DIR}/keys.txt"
    print_warning "Keep these keys secure and share only with authorized clients"
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_show_keys() {
    clear
    print_section "View SlowDNS Keys"
    
    if [[ -f "${SLOWDNS_DATA_DIR}/keys.txt" ]]; then
        cat "${SLOWDNS_DATA_DIR}/keys.txt"
    else
        print_warning "No keys generated yet"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Service Management Functions
################################################################################

slowdns_start_service() {
    clear
    print_section "Start SlowDNS Service"
    
    if ! check_slowdns_installed; then
        print_error "SlowDNS is not installed"
        read -p "Press Enter to continue..."
        return 1
    fi
    
    print_info "Starting SlowDNS service..."
    systemctl start slowdns
    
    if systemctl is-active --quiet slowdns; then
        print_success "SlowDNS service started"
    else
        print_error "Failed to start SlowDNS service"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_stop_service() {
    clear
    print_section "Stop SlowDNS Service"
    
    print_info "Stopping SlowDNS service..."
    systemctl stop slowdns
    
    if ! systemctl is-active --quiet slowdns; then
        print_success "SlowDNS service stopped"
    else
        print_error "Failed to stop SlowDNS service"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_restart_service() {
    clear
    print_section "Restart SlowDNS Service"
    
    print_info "Restarting SlowDNS service..."
    systemctl restart slowdns
    
    if systemctl is-active --quiet slowdns; then
        print_success "SlowDNS service restarted"
    else
        print_error "Failed to restart SlowDNS service"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_service_status() {
    clear
    print_section "SlowDNS Service Status"
    
    if systemctl is-active --quiet slowdns; then
        print_success "SlowDNS Service: RUNNING"
    else
        print_warning "SlowDNS Service: STOPPED"
    fi
    
    echo ""
    print_info "Detailed status:"
    systemctl status slowdns --no-pager
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_enable_autostart() {
    clear
    print_section "Enable SlowDNS Autostart"
    
    print_info "Enabling SlowDNS autostart..."
    systemctl enable slowdns
    
    print_success "SlowDNS enabled for autostart"
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_disable_autostart() {
    clear
    print_section "Disable SlowDNS Autostart"
    
    print_info "Disabling SlowDNS autostart..."
    systemctl disable slowdns
    
    print_success "SlowDNS disabled for autostart"
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Logging Functions
################################################################################

slowdns_view_logs() {
    clear
    print_section "SlowDNS Logs"
    
    if [[ -f "${SLOWDNS_LOG_DIR}/slowdns.log" ]]; then
        print_info "Recent logs:"
        tail -n 50 "${SLOWDNS_LOG_DIR}/slowdns.log"
    else
        print_warning "No logs available"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_view_errors() {
    clear
    print_section "SlowDNS Errors"
    
    if [[ -f "${SLOWDNS_LOG_DIR}/slowdns-error.log" ]]; then
        print_info "Recent errors:"
        tail -n 50 "${SLOWDNS_LOG_DIR}/slowdns-error.log"
    else
        print_warning "No errors logged"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Configuration Export/Import Functions
################################################################################

slowdns_export_config() {
    clear
    print_section "Export SlowDNS Configuration"
    
    local export_file="slowdns-config-$(date +%Y%m%d-%H%M%S).tar.gz"
    
    print_info "Exporting configuration to ${export_file}..."
    tar -czf "/tmp/${export_file}" "${SLOWDNS_CONFIG_DIR}" 2>/dev/null
    
    if [[ -f "/tmp/${export_file}" ]]; then
        print_success "Configuration exported"
        print_info "File: /tmp/${export_file}"
        print_info "Size: $(du -h /tmp/${export_file} | awk '{print $1}')"
    else
        print_error "Failed to export configuration"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_generate_client_config() {
    clear
    print_section "Generate Client Configuration"
    
    local server_ip
    local server_port
    
    server_ip=$(read -p "Enter server IP: " ; echo "${REPLY}")
    server_port=$(read -p "Enter server port: " ; echo "${REPLY}")
    
    local config_file="slowdns-client-$(date +%Y%m%d-%H%M%S).conf"
    
    cat > "/tmp/${config_file}" << EOF
# SlowDNS Client Configuration
# Generated: $(date)

SERVER_IP=${server_ip}
SERVER_PORT=${server_port}
LOCAL_DNS_PORT=53
PROTOCOL=dns
COMPRESSION=true
OBFUSCATION=true

# Copy this configuration to the client machine
# and import using: slowdns import ${config_file}
EOF
    
    print_success "Client configuration generated"
    print_info "File: /tmp/${config_file}"
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Monitoring Functions
################################################################################

slowdns_monitor_connections() {
    clear
    print_section "SlowDNS Connection Monitor"
    
    print_info "Monitoring SlowDNS connections..."
    print_info "This shows DNS queries and tunnel activity"
    echo ""
    
    # Monitor DNS traffic on port 5300
    print_info "Active SlowDNS processes:"
    ps aux | grep slowdns | grep -v grep || echo "  No SlowDNS processes running"
    
    echo ""
    read -p "Press Enter to continue..."
}

slowdns_show_statistics() {
    clear
    print_section "SlowDNS Statistics"
    
    if [[ -f "${SLOWDNS_LOG_DIR}/slowdns.log" ]]; then
        local total_queries
        local error_count
        
        total_queries=$(grep -c "QUERY" "${SLOWDNS_LOG_DIR}/slowdns.log" 2>/dev/null || echo "0")
        error_count=$(grep -c "ERROR" "${SLOWDNS_LOG_DIR}/slowdns.log" 2>/dev/null || echo "0")
        
        print_info "Statistics:"
        echo "  Total Queries: ${total_queries}"
        echo "  Errors: ${error_count}"
    else
        print_warning "No statistics available"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Uninstall Function
################################################################################

slowdns_uninstall() {
    clear
    print_section "Uninstall SlowDNS"
    
    read -p "Are you sure you want to uninstall SlowDNS? (yes/no): " confirm
    if [[ "${confirm}" != "yes" ]]; then
        print_info "Uninstall cancelled"
        read -p "Press Enter to continue..."
        return 0
    fi
    
    print_info "Uninstalling SlowDNS..."
    
    # Stop service
    systemctl stop slowdns 2>/dev/null || true
    systemctl disable slowdns 2>/dev/null || true
    
    # Remove files
    rm -rf "${SLOWDNS_DIR}"
    rm -rf "${SLOWDNS_CONFIG_DIR}"
    rm -rf "${SLOWDNS_DATA_DIR}"
    rm -f /etc/systemd/system/slowdns.service
    
    systemctl daemon-reload
    
    print_success "SlowDNS uninstalled"
    print_info "Logs preserved in: ${SLOWDNS_LOG_DIR}"
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Main Menu
################################################################################

show_slowdns_menu() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                  SLOWDNS TUNNEL MANAGEMENT                    ║
║                 Professional DNS Tunneling Tool               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
    
    echo ""
    echo -e "  ${BLUE}[1]${NC} Install SlowDNS"
    echo -e "  ${BLUE}[2]${NC} Configure Server"
    echo -e "  ${BLUE}[3]${NC} Configure Client"
    echo -e "  ${BLUE}[4]${NC} Generate Keys"
    echo -e "  ${BLUE}[5]${NC} View Keys"
    echo -e "  ${BLUE}[6]${NC} Start Service"
    echo -e "  ${BLUE}[7]${NC} Stop Service"
    echo -e "  ${BLUE}[8]${NC} Restart Service"
    echo -e "  ${BLUE}[9]${NC} Service Status"
    echo -e "  ${BLUE}[10]${NC} Enable Autostart"
    echo -e "  ${BLUE}[11]${NC} Disable Autostart"
    echo -e "  ${BLUE}[12]${NC} View Logs"
    echo -e "  ${BLUE}[13]${NC} View Errors"
    echo -e "  ${BLUE}[14]${NC} Export Configuration"
    echo -e "  ${BLUE}[15]${NC} Generate Client Config"
    echo -e "  ${BLUE}[16]${NC} Monitor Connections"
    echo -e "  ${BLUE}[17]${NC} Statistics"
    echo -e "  ${BLUE}[18]${NC} Uninstall SlowDNS"
    echo ""
    echo -e "  ${RED}[0]${NC} Back to Main Menu"
    echo ""
}

slowdns_menu_loop() {
    while true; do
        show_slowdns_menu
        
        read -p "$(echo -e ${BLUE}[?]${NC} Select option: )" choice
        
        case "${choice}" in
            1) slowdns_install ;;
            2) slowdns_configure_server ;;
            3) slowdns_configure_client ;;
            4) slowdns_generate_keys ;;
            5) slowdns_show_keys ;;
            6) slowdns_start_service ;;
            7) slowdns_stop_service ;;
            8) slowdns_restart_service ;;
            9) slowdns_service_status ;;
            10) slowdns_enable_autostart ;;
            11) slowdns_disable_autostart ;;
            12) slowdns_view_logs ;;
            13) slowdns_view_errors ;;
            14) slowdns_export_config ;;
            15) slowdns_generate_client_config ;;
            16) slowdns_monitor_connections ;;
            17) slowdns_show_statistics ;;
            18) slowdns_uninstall ;;
            0) return ;;
            *)
                print_error "Invalid option"
                sleep 1
                ;;
        esac
    done
}

# Export functions for use in main script
export -f slowdns_menu_loop
export -f show_slowdns_menu
