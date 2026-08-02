#!/bin/bash

# ==================================================
#   SSHX AUTO INSTALLER & FIXER by ManzXD
#   Modified: Auto-Launch Menu & QR Fixed (Bright & Compact)
# ==================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check Root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Please run as root (sudo su)${NC}"
  exit
fi

echo -e "${BLUE}[1/5] Installing Dependencies...${NC}"
# Check OS and install curl + qrencode
if [ -f /etc/debian_version ]; then
    apt-get update -qq && apt-get install -y curl qrencode -qq > /dev/null 2>&1
elif [ -f /etc/redhat-release ]; then
    yum install -y curl qrencode > /dev/null 2>&1
fi
echo -e "${GREEN}      Done.${NC}"

echo -e "${BLUE}[2/5] Installing SSHX Binary...${NC}"
curl -sSf https://sshx.io/get | sh > /dev/null 2>&1
# Move binary so it is recognized by the system
if [ -f "./sshx" ]; then mv ./sshx /usr/local/bin/sshx; fi
if [ -f "$HOME/.sshx/sshx" ]; then mv "$HOME/.sshx/sshx" /usr/local/bin/sshx; fi
chmod +x /usr/local/bin/sshx
echo -e "${GREEN}      Done.${NC}"

echo -e "${BLUE}[3/5] Creating Wrapper Script (Backend)...${NC}"
# === THIS PART HAS BEEN FIXED (ANTI COLOR BUG) ===
cat << 'EOF' > /usr/local/bin/sshx-wrapper
#!/bin/bash
LINK_FILE="/root/sshx_link.txt"
LOGFILE="/tmp/sshx_monitor.log"

# Clean old log
rm -f "$LOGFILE"
echo "Waiting for link to generate..." > "$LINK_FILE"

# Run SSHX in the background
/usr/local/bin/sshx > "$LOGFILE" 2>&1 &
SSHX_PID=$!

# Loop to search for the link in the log
MAX=30
COUNT=0
while [ $COUNT -lt $MAX ]; do
    if grep -q "https://sshx.io/s/" "$LOGFILE"; then
        # Extract the link and REMOVE color codes (%1B[0m) using sed
        LINK=$(grep -o 'https://sshx.io/s/[^ ]*' "$LOGFILE" | sed 's/\x1b\[[0-9;]*m//g' | head -n 1)
        
        echo "$LINK" > "$LINK_FILE"
        chmod 644 "$LINK_FILE"
        break
    fi
    sleep 2
    ((COUNT++))
done

# Keep alive
wait $SSHX_PID
EOF
chmod +x /usr/local/bin/sshx-wrapper
echo -e "${GREEN}      Done (Fix Applied).${NC}"

echo -e "${BLUE}[4/5] Enabling Systemd Service...${NC}"
cat <<EOF > /etc/systemd/system/sshx.service
[Unit]
Description=SSHX Service for ManzXD
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/sshx-wrapper
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sshx > /dev/null 2>&1
systemctl restart sshx
echo -e "${GREEN}      SSHX Service Active & Auto-Start Enabled.${NC}"

echo -e "${BLUE}[5/5] Creating Control Menu...${NC}"
# Create menu with LOOP (While True) so it doesn't exit immediately
cat << 'EOF' > /usr/local/bin/menu-sshx
#!/bin/bash
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'
LINK_FILE="/root/sshx_link.txt"

while true; do
    clear
    echo -e "${GREEN}========================================${NC}"
    echo -e "${YELLOW}       MANZXD SSHX CONTROLLER          ${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "1) 👁️ View QR Code & Link"
    echo -e "2) 🔄 Restart SSHX (New Link)"
    echo -e "3) 🛑 Stop SSHX"
    echo -e "4) 🚪 Exit Menu"
    echo -e ""
    read -p "Choose [1-4]: " opt
    
    case $opt in
        1)
            echo -e "\n${YELLOW}--- Displaying Link & QR ---${NC}"
            if [ -f "$LINK_FILE" ]; then
                LINK=$(cat "$LINK_FILE")
                echo -e "Link: ${YELLOW}$LINK${NC}\n"
                
                # --- NEW EDIT (TAILSCALE-LIKE) ---
                # Force bright white color (\033[97m) + UTF8 (Compact)
                echo -e "\033[97m"
                qrencode -t UTF8 "$LINK"
                echo -e "\033[0m"
                # ---------------------------------
                
            else
                echo -e "${RED}No link available yet. Wait a moment or restart SSHX.${NC}"
            fi
            echo ""
            read -n 1 -s -r -p "Press any key to return to the menu..."
            ;;
        2)
            echo -e "\n${YELLOW}Restarting service...${NC}"
            systemctl restart sshx
            echo "Done. Wait 5 seconds for the link to be generated..."
            sleep 5
            read -n 1 -s -r -p "Press any key to return to the menu..."
            ;;
        3)
            echo -e "\n${RED}Stopping SSHX service...${NC}"
            systemctl stop sshx
            echo "SSHX Stopped."
            read -n 1 -s -r -p "Press any key to return to the menu..."
            ;;
        4)
            echo -e "${GREEN}Exit. Type 'menu-sshx' to return.${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice.${NC}"
            sleep 1
            ;;
    esac
done
EOF
chmod +x /usr/local/bin/menu-sshx

echo -e ""
echo -e "${YELLOW}===========================================${NC}"
echo -e "${GREEN}   INSTALLATION COMPLETE! OPENING MENU...  ${NC}"
echo -e "${YELLOW}===========================================${NC}"

# Wait a moment so the service can generate the link first
sleep 3

# Launch the menu directly
/usr/local/bin/menu-sshx