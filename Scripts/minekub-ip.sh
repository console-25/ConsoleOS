#!/bin/bash

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

DIR="/root/gate-lite"

# Check Root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[ERROR] Run as root! (sudo ./minekube-menu.sh)${NC}"
  exit
fi

clear
echo -e "${CYAN}=== MINEKUBE MANAGER (AUTO-DETECT) ===${NC}"
echo -e "${GREEN}[1]${NC} Install / Reset Config (Automatically Check Files)"
echo -e "${GREEN}[2]${NC} Change Endpoint Name Only"
echo -e "${GREEN}[3]${NC} Change Token Only"
echo -e "${GREEN}[4]${NC} Change Minecraft Backend Port"
echo -e "${RED}[0]${NC} Exit"
echo ""
read -p "Choice: " OPTION

if [ "$OPTION" == "0" ]; then
    exit 0

elif [ "$OPTION" == "1" ]; then
    # --- INSTALL / RESET ---
    echo -e ""
    echo -e "${GREEN}--- NEW SETUP ---${NC}"
    
    # 1. Enter Data First
    echo -e "Enter Minekube TOKEN:"
    read -p "> " TOKEN
    echo -e "Enter Endpoint Name (example: manzxd-server):"
    read -p "> " ENDPOINT_NAME
    echo -e "Enter Minecraft Server Port (Default 25565):"
    read -p "> " BACKEND_PORT
    BACKEND_PORT=${BACKEND_PORT:-25565} 

    # 2. Prepare Folder (Do not delete existing gate file)
    if [ ! -d "$DIR" ]; then
        mkdir -p "$DIR"
    fi
    
    # 3. AUTO-DETECT DOWNLOAD LOGIC
    cd "$DIR"
    if [ -f "gate" ]; then
        echo -e "${CYAN}[INFO] File 'gate' already exists. Skipping download.${NC}"
    else
        echo -e "${YELLOW}[INFO] File 'gate' does not exist. Downloading...${NC}"
        ARCH=$(uname -m)
        if [[ "$ARCH" == "x86_64" ]]; then
             wget -q -O gate https://github.com/minekube/gate/releases/download/v0.62.1/gate_0.62.1_linux_amd64 || wget -q -O gate https://github.com/minekube/gate/releases/download/v0.41.2/gate_linux_amd64
        elif [[ "$ARCH" == "aarch64" ]]; then
             wget -q -O gate https://github.com/minekube/gate/releases/download/v0.62.1/gate_0.62.1_linux_arm64 || wget -q -O gate https://github.com/minekube/gate/releases/download/v0.41.2/gate_linux_arm64
        fi
        chmod +x gate
        echo -e "${GREEN}[OK] Download completed.${NC}"
    fi

    # 4. Stop old service (if any) to update config
    systemctl stop gate 2>/dev/null

    # 5. Create Config File (Offline Mode: TRUE)
    echo "{\"token\": \"$TOKEN\"}" > connect.json
    
    cat <<EOF > config.yml
connect:
  enabled: true
  name: $ENDPOINT_NAME
  allowOfflineModePlayers: true
config:
  bind: 0.0.0.0:25500
  lite:
    enabled: true
    routes:
      - host: '*'
        backend: localhost:$BACKEND_PORT
        proxyProtocol: false
EOF

    # 6. Setup Systemd Service
    cat <<EOF > /etc/systemd/system/gate.service
[Unit]
Description=Minekube Gate Lite Service
After=network.target
[Service]
User=root
WorkingDirectory=$DIR
ExecStart=$DIR/gate -c config.yml
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable gate
    systemctl start gate
    
    echo -e ""
    echo -e "${GREEN}✅ SUCCESS! Server is now running.${NC}"
    echo -e "IP: $ENDPOINT_NAME.play.minekube.net"

elif [ "$OPTION" == "2" ]; then
    # --- CHANGE NAME ---
    if [ ! -f "$DIR/config.yml" ]; then echo "Not installed yet!"; exit 1; fi
    
    OLD_PORT=$(grep "backend:" $DIR/config.yml | awk -F: '{print $3}')
    echo -e "Enter NEW Endpoint Name:"
    read -p "> " NEW_NAME
    
    cd "$DIR"
    cat <<EOF > config.yml
connect:
  enabled: true
  name: $NEW_NAME
  allowOfflineModePlayers: true
config:
  bind: 0.0.0.0:25500
  lite:
    enabled: true
    routes:
      - host: '*'
        backend: localhost:$OLD_PORT
        proxyProtocol: false
EOF
    systemctl restart gate
    echo -e "${GREEN}✅ Name changed to: $NEW_NAME${NC}"

elif [ "$OPTION" == "3" ]; then
    # --- CHANGE TOKEN ---
    if [ ! -f "$DIR/connect.json" ]; then echo "Not installed yet!"; exit 1; fi
    echo -e "Enter NEW TOKEN:"
    read -p "> " NEW_TOKEN
    echo "{\"token\": \"$NEW_TOKEN\"}" > "$DIR/connect.json"
    systemctl restart gate
    echo -e "${GREEN}✅ Token updated!${NC}"

elif [ "$OPTION" == "4" ]; then
    # --- CHANGE PORT ---
    if [ ! -f "$DIR/config.yml" ]; then echo "Not installed yet!"; exit 1; fi
    OLD_NAME=$(grep "name:" $DIR/config.yml | awk '{print $2}')
    echo -e "Enter NEW Minecraft Server Port:"
    read -p "> " NEW_PORT
    
    cd "$DIR"
    cat <<EOF > config.yml
connect:
  enabled: true
  name: $OLD_NAME
  allowOfflineModePlayers: true
config:
  bind: 0.0.0.0:25500
  lite:
    enabled: true
    routes:
      - host: '*'
        backend: localhost:$NEW_PORT
        proxyProtocol: false
EOF
    systemctl restart gate
    echo -e "${GREEN}✅ Port changed to $NEW_PORT!${NC}"

else
    echo "Invalid choice."
fi