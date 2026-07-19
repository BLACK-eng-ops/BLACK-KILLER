# DNS TUNNEL MANAGEMENT GUIDE

## Overview

The BLACK KILLER VPS Management System includes comprehensive DNS tunnel management capabilities, supporting modern DNS-based protocols and tunneling solutions.

## Supported DNS Tunnel Types

### 1. SlowDNS

**Description**: A DNS-based tunneling protocol optimized for high-latency connections and firewalls.

**Features**:
- DNS-over-TCP/UDP support
- Compression and obfuscation
- Automatic failover
- Low bandwidth overhead

**Installation**:
```bash
black-killer
# Navigate to: DNS Tunnel Management → SlowDNS → Install
```

**Configuration**:

**Server Setup**:
```bash
# Configure server settings
DNS_SERVER=8.8.8.8          # Upstream DNS
LISTEN_PORT=5300            # Local listening port
AUTH_KEY=your_secret_key    # Authentication
```

**Client Setup**:
```bash
# Configure client to connect
SERVER_IP=your.server.com
SERVER_PORT=5300
LOCAL_DNS_PORT=53
```

### 2. DNSTT

**Description**: DNS Tunnel Tool - A powerful DNS tunneling solution for network traffic over DNS protocol.

**Features**:
- Full tunnel support
- Multiple upstream DNS support
- Advanced encryption
- Traffic shaping

**Installation**:
```bash
black-killer
# Navigate to: DNS Tunnel Management → DNSTT → Install
```

**Configuration**:
```bash
UPSTREAM_DNS=8.8.8.8
LISTEN_PORT=5353
ENCRYPTION_KEY=your_encryption_key
```

## Key Management

### Generate Keys

```bash
black-killer
# DNS Tunnel Management → SlowDNS → Generate Keys
```

This generates:
- **Authentication Key**: Used for client/server authentication
- **Encryption Key**: Used for traffic encryption

### Key Security

```bash
# Keys are stored securely in:
/var/lib/slowdns/keys.txt

# Permissions:
chmod 600 /var/lib/slowdns/keys.txt
```

**Important**: 
- Keep keys secure and never share publicly
- Rotate keys regularly
- Use strong random keys (minimum 32 characters)

## Configuration

### Server Configuration

**File**: `/etc/slowdns/config.json`

```json
{
  "server": {
    "dns_server": "8.8.8.8",
    "dns_port": 53,
    "listen_port": 5300,
    "listen_ip": "0.0.0.0"
  },
  "security": {
    "encryption": "aes-256",
    "auth_key": "YOUR_AUTH_KEY"
  },
  "logging": {
    "level": "info",
    "file": "/var/log/slowdns/slowdns.log"
  }
}
```

### Client Configuration

**File**: `/etc/slowdns/client-config.json`

```json
{
  "client": {
    "server_ip": "SERVER_IP",
    "server_port": 5300,
    "nameserver": "127.0.0.1",
    "listen_port": 53
  },
  "security": {
    "encryption": "aes-256",
    "auth_key": "AUTH_KEY_FROM_SERVER"
  }
}
```

## Service Management

### Start Services

```bash
# Start SlowDNS
sudo systemctl start slowdns

# Start DNSTT
sudo systemctl start dnstt

# Start all DNS tunnel services
sudo black-killer
# DNS Tunnel Management → [Service] → Start Service
```

### Stop Services

```bash
sudo systemctl stop slowdns
sudo systemctl stop dnstt
```

### Enable Autostart

```bash
sudo systemctl enable slowdns
sudo systemctl enable dnstt
```

### Check Status

```bash
sudo systemctl status slowdns
sudo systemctl status dnstt

# Detailed status
sudo black-killer
# DNS Tunnel Management → [Service] → Service Status
```

## Port Configuration

### Default Ports

| Service | Protocol | Port | Purpose |
|---------|----------|------|----------|
| SlowDNS | UDP | 5300 | DNS tunneling |
| DNSTT | UDP | 5353 | DNS tunnel tool |
| Standard DNS | UDP/TCP | 53 | Standard DNS |

### Custom Ports

```bash
# Edit configuration file
sudo nano /etc/slowdns/config.json

# Or use BLACK KILLER menu:
black-killer
# DNS Tunnel Management → Configure Server
```

## Firewall Configuration

### UFW Rules

```bash
# Allow DNS tunnel ports
sudo ufw allow 5300/udp
sudo ufw allow 5353/udp

# Or use BLACK KILLER:
black-killer
# DNS Tunnel Management → Firewall Rules for DNS
```

### IPTables Rules

```bash
# Allow SlowDNS
sudo iptables -A INPUT -p udp --dport 5300 -j ACCEPT

# Allow DNSTT
sudo iptables -A INPUT -p udp --dport 5353 -j ACCEPT

# Save rules
sudo iptables-save > /etc/iptables/rules.v4
```

## Logging

### Log Files

```bash
# SlowDNS logs
/var/log/slowdns/slowdns.log
/var/log/slowdns/slowdns-error.log

# DNSTT logs
/var/log/dnstt/dnstt.log
```

### View Logs

```bash
# View recent logs
tail -f /var/log/slowdns/slowdns.log

# View with grep
grep ERROR /var/log/slowdns/slowdns-error.log

# Or use BLACK KILLER:
black-killer
# DNS Tunnel Management → DNS Tunnel Logs
```

### Log Rotation

Logs are automatically rotated based on configuration in:
```bash
/etc/logrotate.d/black-killer
```

## Diagnostics

### Check Connectivity

```bash
# Test DNS resolution
nslookup google.com 8.8.8.8

# Test connectivity
ping 8.8.8.8

# Or use BLACK KILLER:
black-killer
# DNS Tunnel Management → DNS Tunnel Diagnostics
```

### Monitor Performance

```bash
# Check listening ports
netstat -tuln | grep -E ":(5300|5353)"

# Monitor connections
watch 'ss -tuln | grep -E ":(5300|5353)"'

# Or use BLACK KILLER:
black-killer
# DNS Tunnel Management → Performance Monitoring
```

## Troubleshooting

### Service Won't Start

```bash
# Check logs
journalctl -u slowdns -n 50

# Verify configuration
sudo systemctl status slowdns

# Check port availability
sudo lsof -i :5300
```

### Connection Issues

```bash
# Test DNS resolution
dig @127.0.0.1 -p 5300 google.com

# Check firewall rules
sudo ufw status

# Test connectivity
telnet SERVER_IP 5300
```

### Performance Issues

```bash
# Monitor resource usage
top

# Check bandwidth
iftop

# Monitor DNS queries
sudo tcpdump -i any -n port 5300
```

## Configuration Export/Import

### Export Configuration

```bash
# Using BLACK KILLER
black-killer
# DNS Tunnel Management → Export DNS Configurations

# Manual export
tar -czf dns-backup.tar.gz /etc/slowdns /etc/dnstt
```

### Import Configuration

```bash
# Manual import
tar -xzf dns-backup.tar.gz -C /

# Restart services
sudo systemctl restart slowdns
sudo systemctl restart dnstt
```

## Security Best Practices

1. **Use Strong Keys**: Generate keys with sufficient entropy
   ```bash
   openssl rand -hex 32
   ```

2. **Secure Transfer**: Never transmit keys over insecure channels

3. **Regular Rotation**: Change keys periodically

4. **Monitor Logs**: Review logs regularly for suspicious activity

5. **Firewall Hardening**: Restrict access to tunnel ports
   ```bash
   sudo ufw allow from AUTHORIZED_IP to any port 5300
   ```

6. **Update Regularly**: Keep DNS tunnel tools updated

7. **Backup Configuration**: Regular backups of secure configurations
   ```bash
   tar -czf config-backup.tar.gz /etc/slowdns
   ```

## Advanced Configuration

### Load Balancing

```json
{
  "server": {
    "dns_servers": [
      "8.8.8.8:53",
      "1.1.1.1:53",
      "208.67.222.222:53"
    ]
  }
}
```

### Connection Pooling

```json
{
  "performance": {
    "max_connections": 1000,
    "connection_timeout": 30,
    "keep_alive": true
  }
}
```

### Traffic Shaping

```json
{
  "traffic_shaping": {
    "rate_limit": "100Mbps",
    "burst_size": "50MB",
    "enabled": true
  }
}
```

## Integration

### With OpenVPN

```bash
# Use DNS tunnel as resolver for OpenVPN
# In OpenVPN config:
dhcp-option DNS 127.0.0.1
```

### With WireGuard

```bash
# Configure DNS in WireGuard peers
# In wg-quick config:
DNS = 127.0.0.1
```

## Performance Monitoring

```bash
# Monitor DNS queries per second
grep "query" /var/log/slowdns/slowdns.log | wc -l

# Monitor errors
grep "ERROR" /var/log/slowdns/slowdns-error.log | wc -l

# Monitor latency
grep "latency" /var/log/slowdns/slowdns.log
```

## References

- SlowDNS Documentation: https://github.com/xjasonlyu/tun2socks
- DNSTT Documentation: https://www.dns.toys/
- DNS Protocol: RFC 1035
- DNS over TCP: RFC 7766

## Support

For additional help:

- **Contact**: +255658785522
- **GitHub**: https://github.com/BLACK-eng-ops/BLACK-KILLER
- **Email**: support@blackkiller.dev

---

**Last Updated**: 2024
**BLACK KILLER VPS Management System v1.0.0**
