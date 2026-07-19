#!/bin/bash

################################################################################
# BLACK KILLER - DNS TUNNEL MANAGEMENT MODULE
################################################################################
# Comprehensive DNS Tunneling and Management
# Supports: SlowDNS, DNSTT, and other DNS-based protocols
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

# DNS Tunnel directories
DNS_TUNNEL_DIR="/opt/dns-tunnels"
DNS_CONFIG_DIR="/etc/dns-tunnels"
DNS_LOG_DIR="/var/log/dns-tunnels"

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
# DNS Tunnel Functions
################################################################################

dns_tunnel_setup_directories() {
    mkdir -p "${DNS_TUNNEL_DIR}"
    mkdir -p "${DNS_CONFIG_DIR}"
    mkdir -p "${DNS_LOG_DIR}"
    chmod 755 "${DNS_TUNNEL_DIR}"
    chmod 755 "${DNS_CONFIG_DIR}"
    chmod 755 "${DNS_LOG_DIR}"
}

dns_tunnel_show_menu() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║            DNS TUNNEL MANAGEMENT CENTER                       ║
║         Comprehensive DNS Tunneling Solutions                ║
╚═════════════════════════════════════════════════════════���═════╝
EOF
    echo -e "${NC}"
    
    echo ""
    echo -e "  ${BLUE}[1]${NC} SlowDNS Management"
    echo -e "  ${BLUE}[2]${NC} DNSTT Management"
    echo -e "  ${BLUE}[3]${NC} Create DNS Tunnel Configuration"
    echo -e "  ${BLUE}[4]${NC} View All DNS Services Status"
    echo -e "  ${BLUE}[5]${NC} DNS Tunnel Diagnostics"
    echo -e "  ${BLUE}[6]${NC} Export DNS Configurations"
    echo -e "  ${BLUE}[7]${NC} Import DNS Configurations"
    echo -e "  ${BLUE}[8]${NC} Firewall Rules for DNS"
    echo -e "  ${BLUE}[9]${NC} DNS Tunnel Logs"
    echo -e "  ${BLUE}[10]${NC} Performance Monitoring"
    echo ""
    echo -e "  ${RED}[0]${NC} Back to Main Menu"
    echo ""
}

dns_tunnel_create_config() {
    clear
    print_section "Create DNS Tunnel Configuration"
    
    local tunnel_name
    local tunnel_type
    local local_port
    local remote_server
    local remote_port
    
    tunnel_name=$(read -p "Enter tunnel name: " ; echo "${REPLY}")
    echo ""
    echo "Tunnel type:"
    echo "  1) SlowDNS"
    echo "  2) DNSTT"
    tunnel_type=$(read -p "Select type (1-2): " ; echo "${REPLY}")
    local_port=$(read -p "Enter local port: " ; echo "${REPLY}")
    remote_server=$(read -p "Enter remote server IP/domain: " ; echo "${REPLY}")
    remote_port=$(read -p "Enter remote port: " ; echo "${REPLY}")
    
    local config_file="${DNS_CONFIG_DIR}/${tunnel_name}.conf"
    
    cat > "${config_file}" << EOF
# DNS Tunnel Configuration: ${tunnel_name}
# Created: $(date)

TUNNEL_NAME="${tunnel_name}"
TUNNEL_TYPE=$([[ "${tunnel_type}" == "1" ]] && echo "slowdns" || echo "dnstt")
LOCAL_PORT=${local_port}
REMOTE_SERVER="${remote_server}"
REMOTE_PORT=${remote_port}
STATUS=active
CREATED=$(date +%s)
EOF
    
    chmod 600 "${config_file}"
    
    print_success "Configuration created: ${config_file}"
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_view_all_status() {
    clear
    print_section "DNS Tunnel Services Status"
    
    print_info "Checking all DNS tunnel services..."
    echo ""
    
    # Check SlowDNS
    echo -e "${CYAN}SlowDNS:${NC}"
    if systemctl is-active --quiet slowdns 2>/dev/null; then
        print_success "Running"
    else
        print_warning "Not running or not installed"
    fi
    echo ""
    
    # Check DNSTT
    echo -e "${CYAN}DNSTT:${NC}"
    if systemctl is-active --quiet dnstt 2>/dev/null; then
        print_success "Running"
    else
        print_warning "Not running or not installed"
    fi
    echo ""
    
    # List configurations
    echo -e "${CYAN}Configurations:${NC}"
    if [[ -d "${DNS_CONFIG_DIR}" ]] && [[ $(ls -1 "${DNS_CONFIG_DIR}"/*.conf 2>/dev/null | wc -l) -gt 0 ]]; then
        ls -1 "${DNS_CONFIG_DIR}"/*.conf | while read -r conf; do
            echo "  - $(basename "${conf}")"
        done
    else
        echo "  No configurations found"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_diagnostics() {
    clear
    print_section "DNS Tunnel Diagnostics"
    
    print_info "Running DNS tunnel diagnostics..."
    echo ""
    
    # Check DNS connectivity
    echo -e "${YELLOW}DNS Connectivity:${NC}"
    if ping -c 1 8.8.8.8 &> /dev/null; then
        print_success "Internet connectivity: OK"
    else
        print_error "Internet connectivity: FAILED"
    fi
    echo ""
    
    # Check DNS resolution
    echo -e "${YELLOW}DNS Resolution:${NC}"
    if nslookup google.com 8.8.8.8 &> /dev/null; then
        print_success "DNS resolution: OK"
    else
        print_error "DNS resolution: FAILED"
    fi
    echo ""
    
    # Check listening ports
    echo -e "${YELLOW}Listening Ports:${NC}"
    if command -v netstat &> /dev/null; then
        netstat -tuln 2>/dev/null | grep -E ":(53|5300|5353)" || echo "  No DNS-related ports listening"
    elif command -v ss &> /dev/null; then
        ss -tuln 2>/dev/null | grep -E ":(53|5300|5353)" || echo "  No DNS-related ports listening"
    fi
    echo ""
    
    # Check open files
    echo -e "${YELLOW}Services:${NC}"
    echo "  Systemd services:"
    systemctl list-units --type=service --state=running | grep -E "(slowdns|dnstt)" || echo "    No DNS tunnel services running"
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_export_config() {
    clear
    print_section "Export DNS Configurations"
    
    local export_file="dns-tunnels-backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    
    print_info "Exporting DNS configurations..."
    tar -czf "/tmp/${export_file}" "${DNS_CONFIG_DIR}" 2>/dev/null || true
    
    if [[ -f "/tmp/${export_file}" ]]; then
        print_success "Configurations exported"
        print_info "File: /tmp/${export_file}"
        print_info "Size: $(du -h /tmp/${export_file} | awk '{print $1}')"
    else
        print_error "Failed to export configurations"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_firewall_rules() {
    clear
    print_section "Firewall Rules for DNS Tunnels"
    
    print_info "Configuring firewall for DNS tunnels..."
    echo ""
    
    # Allow DNS ports
    echo -e "${YELLOW}Recommended firewall rules:${NC}"
    echo "  Port 53:   DNS (Standard DNS)"
    echo "  Port 5300: SlowDNS (Default)"
    echo "  Port 5353: DNSTT (Default)"
    echo ""
    
    read -p "Apply these rules? (yes/no): " apply_rules
    if [[ "${apply_rules}" == "yes" ]]; then
        if command -v ufw &> /dev/null; then
            ufw allow 53/udp
            ufw allow 5300/udp
            ufw allow 5353/udp
            print_success "Firewall rules applied"
        else
            print_warning "UFW not available. Configure manually."
        fi
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_view_logs() {
    clear
    print_section "DNS Tunnel Logs"
    
    if [[ -f "${DNS_LOG_DIR}/dns-tunnels.log" ]]; then
        print_info "Recent logs:"
        tail -n 50 "${DNS_LOG_DIR}/dns-tunnels.log"
    else
        print_warning "No logs found"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_performance() {
    clear
    print_section "DNS Tunnel Performance Monitoring"
    
    print_info "Monitoring DNS tunnel performance..."
    echo ""
    
    # Check packet statistics
    if command -v ifstat &> /dev/null; then
        print_info "Network interface statistics:"
        ifstat -i eth0,eth1,wlan0 1 1 2>/dev/null || true
    fi
    
    # Check service resource usage
    print_info "Service resource usage:"
    ps aux | grep -E "(slowdns|dnstt)" | grep -v grep || echo "  No tunnel processes running"
    
    echo ""
    read -p "Press Enter to continue..."
}

dns_tunnel_menu_loop() {
    while true; do
        dns_tunnel_show_menu
        
        read -p "$(echo -e ${BLUE}[?]${NC} Select option: )" choice
        
        case "${choice}" in
            1)
                # Source SlowDNS module and call menu
                source "$(dirname "${BASH_SOURCE[0]}")/slowdns.sh"
                slowdns_menu_loop
                ;;
            2)
                # Source DNSTT module and call menu
                source "$(dirname "${BASH_SOURCE[0]}")/dnstt.sh"
                dnstt_menu_loop
                ;;
            3) dns_tunnel_create_config ;;
            4) dns_tunnel_view_all_status ;;
            5) dns_tunnel_diagnostics ;;
            6) dns_tunnel_export_config ;;
            7) print_info "Feature in development" ; sleep 2 ;;
            8) dns_tunnel_firewall_rules ;;
            9) dns_tunnel_view_logs ;;
            10) dns_tunnel_performance ;;
            0) return ;;
            *)
                print_error "Invalid option"
                sleep 1
                ;;
        esac
    done
}

# Initialize
dns_tunnel_setup_directories

# Export functions
export -f dns_tunnel_menu_loop
