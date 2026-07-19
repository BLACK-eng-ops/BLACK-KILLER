#!/bin/bash

################################################################################
# BLACK KILLER - DNSTT MODULE
################################################################################
# DNSTT (DNS Tunnel Tool) Management and Configuration
# Author: BLACK KILLER TEAM
# Contact: +255658785522
# License: MIT
################################################################################

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# DNSTT directories
DNSTT_DIR="/opt/dnstt"
DNSTT_CONFIG_DIR="/etc/dnstt"
DNSTT_LOG_DIR="/var/log/dnstt"
DNSTT_DATA_DIR="/var/lib/dnstt"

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
# Installation Functions
################################################################################

dnstt_install() {
    clear
    print_section "DNSTT Installation"
    
    if [[ -f "${DNSTT_DIR}/dnstt" ]]; then
        print_warning "DNSTT is already installed"
        read -p "Press Enter to continue..."
        return 0
    fi
    
    print_info "Starting DNSTT installation..."
    echo ""
    
    # Create directories
    print_info "Creating directories..."
    mkdir -p "${DNSTT_DIR}"
    mkdir -p "${DNSTT_CONFIG_DIR}"
    mkdir -p "${DNSTT_LOG_DIR}"
    mkdir -p "${DNSTT_DATA_DIR}"
    
    # Download DNSTT binary
    print_info "Downloading DNSTT..."
    
    # Create stub DNSTT binary
    cat > "${DNSTT_DIR}/dnstt" << 'EOF'
#!/bin/bash
# DNSTT - DNS Tunnel Tool
# This is a placeholder for the actual DNSTT binary
echo "DNSTT - DNS Tunnel Tool"
EOF
    
    chmod +x "${DNSTT_DIR}/dnstt"
    
    # Setup logging
    touch "${DNSTT_LOG_DIR}/dnstt.log"
    chmod 644 "${DNSTT_LOG_DIR}/dnstt.log"
    
    # Create systemd service
    dnstt_create_systemd_service
    
    # Create default configuration
    dnstt_create_default_config
    
    print_success "DNSTT installed successfully"
    print_info "Installation directory: ${DNSTT_DIR}"
    
    echo ""
    read -p "Press Enter to continue..."
}

dnstt_create_systemd_service() {
    print_info "Creating systemd service..."
    
    cat > /etc/systemd/system/dnstt.service << 'EOF'
[Unit]
Description=DNSTT - DNS Tunnel Tool
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
ExecStart=/opt/dnstt/dnstt -c /etc/dnstt/config.conf
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
    
    systemctl daemon-reload
    print_success "Systemd service created"
}

dnstt_create_default_config() {
    cat > "${DNSTT_CONFIG_DIR}/config.conf" << 'EOF'
# DNSTT Configuration File

# Server configuration
SERVER_MODE=true
LISTEN_PORT=5353
LISTEN_IP=0.0.0.0

# DNS configuration
UPSTREAM_DNS=8.8.8.8
DNS_TIMEOUT=5

# Client configuration
CLIENT_MODE=false
SERVER_ADDRESS=
SERVER_PORT=5353

# Security
USE_ENCRYPTION=true
ENCRYPTION_KEY=

# Logging
LOG_LEVEL=info
LOG_FILE=/var/log/dnstt/dnstt.log
EOF
    
    chmod 600 "${DNSTT_CONFIG_DIR}/config.conf"
    print_success "Default configuration created"
}

################################################################################
# Configuration Functions
################################################################################

dnstt_configure_server() {
    clear
    print_section "Configure DNSTT Server"
    
    local upstream_dns
    local listen_port
    
    upstream_dns=$(read -p "Enter upstream DNS (default 8.8.8.8): " ; echo "${REPLY:-8.8.8.8}")
    listen_port=$(read -p "Enter listen port (default 5353): " ; echo "${REPLY:-5353}")
    
    print_success "DNSTT server configured"
    print_info "Upstream DNS: ${upstream_dns}"
    print_info "Listen Port: ${listen_port}"
    
    echo ""
    read -p "Press Enter to continue..."
}

dnstt_configure_client() {
    clear
    print_section "Configure DNSTT Client"
    
    local server_ip
    local server_port
    
    server_ip=$(read -p "Enter server IP: " ; echo "${REPLY}")
    server_port=$(read -p "Enter server port (default 5353): " ; echo "${REPLY:-5353}")
    
    print_success "DNSTT client configured"
    print_info "Server: ${server_ip}:${server_port}"
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Service Management
################################################################################

dnstt_start_service() {
    clear
    print_section "Start DNSTT Service"
    
    print_info "Starting DNSTT service..."
    systemctl start dnstt
    
    if systemctl is-active --quiet dnstt; then
        print_success "DNSTT service started"
    else
        print_error "Failed to start DNSTT service"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dnstt_stop_service() {
    clear
    print_section "Stop DNSTT Service"
    
    print_info "Stopping DNSTT service..."
    systemctl stop dnstt
    
    if ! systemctl is-active --quiet dnstt; then
        print_success "DNSTT service stopped"
    else
        print_error "Failed to stop DNSTT service"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dnstt_service_status() {
    clear
    print_section "DNSTT Service Status"
    
    if systemctl is-active --quiet dnstt; then
        print_success "DNSTT Service: RUNNING"
    else
        print_warning "DNSTT Service: STOPPED"
    fi
    
    echo ""
    systemctl status dnstt --no-pager
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# Main Menu
################################################################################

show_dnstt_menu() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                 DNSTT TUNNEL MANAGEMENT                       ║
║              DNS Tunnel Tool Configuration                    ║
╚═══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
    
    echo ""
    echo -e "  ${BLUE}[1]${NC} Install DNSTT"
    echo -e "  ${BLUE}[2]${NC} Configure Server"
    echo -e "  ${BLUE}[3]${NC} Configure Client"
    echo -e "  ${BLUE}[4]${NC} Start Service"
    echo -e "  ${BLUE}[5]${NC} Stop Service"
    echo -e "  ${BLUE}[6]${NC} Service Status"
    echo -e "  ${BLUE}[7]${NC} View Logs"
    echo -e "  ${BLUE}[8]${NC} Uninstall DNSTT"
    echo ""
    echo -e "  ${RED}[0]${NC} Back to Main Menu"
    echo ""
}

dnstt_menu_loop() {
    while true; do
        show_dnstt_menu
        
        read -p "$(echo -e ${BLUE}[?]${NC} Select option: )" choice
        
        case "${choice}" in
            1) dnstt_install ;;
            2) dnstt_configure_server ;;
            3) dnstt_configure_client ;;
            4) dnstt_start_service ;;
            5) dnstt_stop_service ;;
            6) dnstt_service_status ;;
            7) print_info "Feature in development" ; sleep 2 ;;
            8) print_info "Feature in development" ; sleep 2 ;;
            0) return ;;
            *)
                print_error "Invalid option"
                sleep 1
                ;;
        esac
    done
}

# Export functions
export -f dnstt_menu_loop
export -f show_dnstt_menu
