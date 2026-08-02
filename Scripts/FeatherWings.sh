#!/bin/bash
# FeatherWings Fixer & Installer (Auto-Config Edition)
# FIXED VERSION: Forces Config Path & Auto-Opens Nano

# Check for Root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (sudo)."
    exit 1
fi

# Colors
NC=$'\033[0m'
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
BOLD=$'\033[1m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_error() { echo -e "${RED}[FAIL]${NC} $1"; }

echo "========================================"
echo -e "${GREEN}${BOLD}FeatherWings Installer + Auto Config${NC}"
echo "========================================"

# 1. Update System & Install Dependencies (Add nano to be safe)
log_info "Updating package lists..."
apt-get update -qq
apt-get install -y -qq curl sudo ca-certificates gnupg lsb-release nano

# 2. Stop Service if running
log_info "Stopping existing service..."
systemctl stop featherwings 2>/dev/null

# 3. Create Directory Structure (FORCED to /etc/featherpanel)
log_info "Fixing directory structure..."
mkdir -p /etc/featherpanel
mkdir -p /var/lib/featherpanel/volumes
mkdir -p /var/lib/featherpanel/archives
mkdir -p /var/lib/featherpanel/backups
mkdir -p /var/log/featherpanel
mkdir -p /tmp/featherpanel

# 4. Download Wings Binary
ARCH=$(uname -m)
log_info "Downloading fresh Wings binary..."

if [[ "$ARCH" == "x86_64" ]]; then
    curl -L -o /usr/local/bin/featherwings "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_amd64"
elif [[ "$ARCH" == "aarch64" ]]; then
    curl -L -o /usr/local/bin/featherwings "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_arm64"
else
    log_error "Unsupported architecture: $ARCH"
    exit 1
fi

chmod +x /usr/local/bin/featherwings
log_success "Binary downloaded."

# 5. Create Systemd Service
log_info "Recreating systemd service..."

cat <<EOF > /etc/systemd/system/featherwings.service
[Unit]
Description=FeatherWings Daemon
After=docker.service
Requires=docker.service
PartOf=docker.service

[Service]
User=root
WorkingDirectory=/etc/featherpanel
LimitNOFILE=4096
PIDFile=/var/run/wings/daemon.pid
ExecStart=/usr/local/bin/featherwings --config /etc/featherpanel/config.yml
Restart=always
RestartSec=5
StartLimitInterval=180
StartLimitBurst=30
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# 6. Enable Service
systemctl daemon-reload
systemctl enable featherwings
log_success "System installed successfully!"

# 7. AUTO CONFIGURATION SECTION
echo ""
echo -e "${YELLOW}=========================================================${NC}"
echo -e "${YELLOW}               TIME TO CONFIGURE!                        ${NC}"
echo -e "${YELLOW}=========================================================${NC}"
echo "Prepare the configuration token from the Admin Panel now."
echo "Tips for Cloudflare Tunnel:"
echo "1. Paste the config."
echo "2. Change 'ssl: true' to 'false'."
echo "3. Change 'port: 443' (or another) to '8080'."
echo ""
read -p "Press [ENTER] to open the Nano editor..."

# Open Nano directly to the config file
nano /etc/featherpanel/config.yml

# After the user exits Nano (CTRL+X, Y, Enter), continue here:
echo ""
log_info "Starting FeatherWings..."
systemctl restart featherwings
sleep 2

# Check status without making the screen stuck
log_info "Last Status:"
systemctl status featherwings --no-pager

echo ""
echo -e "${GREEN}${BOLD}DONE! Check your Panel now.${NC}"