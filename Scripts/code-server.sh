#!/bin/bash

echo "==========================================="
echo "  Starting Code Server Auto-Restart Setup  "
echo "==========================================="

cd ~

echo "[1/7] Fetching the latest version from GitHub..."
LATEST=$(curl -s https://api.github.com/repos/coder/code-server/releases/latest | grep tag_name | cut -d '"' -f 4)

if [ -z "$LATEST" ]; then
  echo "Failed to fetch the latest version!"
  exit 1
fi

echo "Latest version: $LATEST"

echo "[2/7] Cleaning old files..."
sudo rm -rf code-server-*-linux-amd64
sudo rm -f code-server.tar.gz
sudo rm -rf /opt/code-server

echo "[3/7] Downloading Code Server $LATEST..."
curl -L -o code-server.tar.gz https://github.com/coder/code-server/releases/download/$LATEST/code-server-$LATEST-linux-amd64.tar.gz

echo "[4/7] Extracting files..."
tar -xzf code-server.tar.gz

echo "[5/7] Moving to /opt/code-server..."
sudo mv code-server-$LATEST-linux-amd64 /opt/code-server

echo "[6/7] Creating systemctl service..."
sudo tee /etc/systemd/system/code-server.service > /dev/null <<EOF
[Unit]
Description=Code Server
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/code-server
Environment="PASSWORD=console"
ExecStart=/opt/code-server/bin/code-server --bind-addr 0.0.0.0:3030
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "[7/7] Enabling and starting service..."
sudo systemctl daemon-reload
sudo systemctl enable code-server
sudo systemctl restart code-server

rm -f code-server.tar.gz

echo "========================================="
echo "  Installation Done! 🔥"
echo "  Installed version: $LATEST"
echo "  Access: http://IP:3030"
echo "========================================="