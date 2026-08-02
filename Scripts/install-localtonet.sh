#!/bin/bash

# =======================================================
#  LocaltoNet Smart Installer (Systemd)
#  Features: Auto-Save Token & Background Service
# =======================================================

TOKEN_FILE="/etc/localtonet_token"

# Make sure the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Please run this script using sudo/root!"
  exit 1
fi

clear
echo "--------------------------------------------------"
echo "⚙️  STARTING LOCALTONET SMART SETUP..."
echo "--------------------------------------------------"

# 1. CHECK & REQUEST TOKEN (SAVE LOGIC)
# Check whether the token file exists and contains data
if [[ -f "$TOKEN_FILE" && -s "$TOKEN_FILE" ]]; then
    MY_TOKEN=$(cat "$TOKEN_FILE")
    echo "✅ Saved token found!"
    echo "🔑 Using Token: ${MY_TOKEN:0:10}......"
else
    echo "⚠️  Token has not been saved yet."
    echo "--------------------------------------------------"
    read -p "👉 Paste your LocaltoNet Auth Token here: " USER_INPUT
    
    # Validate so it is not empty
    if [[ -z "$USER_INPUT" ]]; then
        echo "❌ Token cannot be empty!"
        exit 1
    fi
    
    # Save token to file
    echo "$USER_INPUT" > "$TOKEN_FILE"
    MY_TOKEN="$USER_INPUT"
    echo "💾 Token saved successfully! You won't need to enter it again."
fi

# 2. CLEANUP (Stop the old service)
echo
echo "🧹 Cleaning up old service..."
systemctl stop localtonet 2>/dev/null
systemctl disable localtonet 2>/dev/null
pkill -f localtonet
rm -f /etc/systemd/system/localtonet.service

# 3. INSTALL APPLICATION
# If it is not installed, download it first
if ! command -v localtonet &> /dev/null; then
    echo "⬇️  Downloading LocaltoNet..."
    curl -fsSL https://localtonet.com/install.sh | sh
    
    # Move it to the system directory for a cleaner setup
    if [ -f "localtonet" ]; then
        mv localtonet /usr/bin/localtonet
        chmod +x /usr/bin/localtonet
    fi
else
    echo "✅ LocaltoNet is already installed."
fi

# 4. LOGIN TO ACCOUNT
echo "🔌 Connecting Token..."
localtonet authtoken "$MY_TOKEN"

if [ $? -ne 0 ]; then
    echo "❌ Login failed! The token may be incorrect."
    echo "💡 Remove the old token file with: rm $TOKEN_FILE"
    echo "   Then run this script again."
    exit 1
fi

# 5. CREATE BACKGROUND SERVICE (Systemd)
echo "📝 Creating Background Service..."

cat <<EOF > /etc/systemd/system/localtonet.service
[Unit]
Description=LocaltoNet Tunnel Service
After=network.target

[Service]
# Run without arguments so it reads the Dashboard settings (Permanent IP)
ExecStart=/usr/bin/localtonet
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

# 6. START SERVICE
echo "🚀 Enabling Server..."
systemctl daemon-reload
systemctl enable localtonet
systemctl start localtonet

echo
echo "=================================================="
echo "🎉 SUCCESS! SERVER IS NOW RUNNING IN THE BACKGROUND"
echo "=================================================="
echo "✅ Token saved at: $TOKEN_FILE"
echo "✅ Server will automatically start after a VPS restart"
echo
echo "👉 Check Status & IP (View Logs):"
echo "   journalctl -u localtonet -n 20 --no-pager"
echo "=================================================="