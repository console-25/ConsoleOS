#!/bin/bash

# Colors for better readability
HIJAU='\033[0;32m'
MERAH='\033[0;31m'
KUNING='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

# Check Root
if [ "$EUID" -ne 0 ]; then
  echo -e "${MERAH}ERROR: Please run as root! (sudo ./tunnel.sh)${RESET}"
  exit
fi

# Tailscale Installation Function (Stored outside the loop)
install_tailscale() {
    if ! command -v tailscale &> /dev/null; then
        echo -e "\n${KUNING}[*] Installing Tailscale...${RESET}"
        curl -fsSL https://tailscale.com/install.sh | sh
        echo -e "${HIJAU}[+] Tailscale installed!${RESET}"
        sudo tailscale up
    else
        echo -e "${HIJAU}[✓] Tailscale is already ready.${RESET}"
    fi
}

# --- MAIN MENU LOOP ---
while true; do
    clear
    echo -e "${CYAN}=============================================${RESET}"
    echo -e "${KUNING}   MINECRAFT TUNNEL MANAGER V3.0 (Auto-Loop)   ${RESET}"
    echo -e "${CYAN}=============================================${RESET}"
    echo ""
    echo "Choose Menu:"
    echo -e "[1] ${HIJAU}New Install / Initial Setup${RESET}"
    echo -e "[2] ${KUNING}Add New Port${RESET} (Server #2, etc.)"
    echo -e "[3] ${CYAN}Check Status & IP${RESET}"
    echo -e "[0] Exit"
    echo ""
    read -p "Choose Number (0-3): " MENU

    case $MENU in
        1)
            # === MENU 1: INITIAL SETUP ===
            echo -e "\n--- INITIAL SETUP ---"
            echo "Which VPS are you currently on?"
            echo -e "[1] ${HIJAU}PRIVATE VPS${RESET} (Game Server Location)"
            echo -e "[2] ${HIJAU}PUBLIC VPS${RESET}  (Bridge / Public IP)"
            read -p "Choose (1/2): " ROLE

            if [ "$ROLE" == "1" ]; then
                install_tailscale
                IP_TS=$(tailscale ip -4)
                echo -e "\n${HIJAU}=============================================${RESET}"
                echo -e "PRIVATE VPS SETUP COMPLETE!"
                echo -e "Save this IP for configuration on the Public VPS:"
                echo -e "${KUNING}Tailscale IP: ${IP_TS}${RESET}"
                echo -e "${HIJAU}=============================================${RESET}"
            
            elif [ "$ROLE" == "2" ]; then
                install_tailscale
                echo -e "\n${KUNING}[*] Installing Rinetd (Bridge)...${RESET}"
                apt update && apt install rinetd -y
                
                read -p "Enter Private VPS Tailscale IP: " TARGET_IP
                read -p "Enter Main Game Port (Default 25565): " PORT_GAME
                PORT_GAME=${PORT_GAME:-25565}

                cp /etc/rinetd.conf /etc/rinetd.conf.bak 2>/dev/null
                echo "# Minecraft Auto-Tunnel Configuration" > /etc/rinetd.conf
                echo "0.0.0.0 $PORT_GAME $TARGET_IP $PORT_GAME" >> /etc/rinetd.conf
                
                systemctl restart rinetd
                ufw allow $PORT_GAME/tcp > /dev/null 2>&1
                
                IP_PUB=$(curl -s ifconfig.me)
                echo -e "\n${HIJAU}[SUCCESS] Setup Complete!${RESET}"
                echo -e "Public IP: ${KUNING}${IP_PUB}:${PORT_GAME}${RESET}"
            fi
            
            echo ""
            read -p "Press ENTER to return to the menu..."
            ;;

        2)
            # === MENU 2: ADD NEW PORT ===
            echo -e "\n${KUNING}--- ADD NEW SERVER (ADD PORT) ---${RESET}"
            
            # Check whether rinetd exists (Indicates this is the Public VPS)
            if ! command -v rinetd &> /dev/null; then
                echo -e "${MERAH}Error: Rinetd not found. Is this the Public VPS?${RESET}"
                echo -e "Please select menu [1] first to perform the initial installation."
                read -p "Press ENTER to return..."
                continue
            fi

            echo -e "Enter New Server Data:"
            read -p "Private VPS Tailscale IP (Target): " TARGET_IP
            read -p "New Port to Open (e.g. 25566): " NEW_PORT
            
            if [[ -z "$NEW_PORT" ]]; then
                echo -e "${MERAH}Port cannot be empty!${RESET}"
            else
                echo "0.0.0.0 $NEW_PORT $TARGET_IP $NEW_PORT" >> /etc/rinetd.conf
                echo -e "${KUNING}[*] Restarting services...${RESET}"
                systemctl restart rinetd
                ufw allow $NEW_PORT/tcp > /dev/null 2>&1
                
                IP_PUB=$(curl -s ifconfig.me)
                echo -e "\n${HIJAU}[SUCCESS] New Server Added!${RESET}"
                echo -e "Players can join using: ${KUNING}${IP_PUB}:${NEW_PORT}${RESET}"
            fi
            
            echo ""
            read -p "Press ENTER to return to the menu..."
            ;;

        3)
            # === MENU 3: CHECK STATUS ===
            echo -e "\n${CYAN}--- CURRENT STATUS ---${RESET}"
            if command -v tailscale &> /dev/null; then
                echo -e "Tailscale Status: $(tailscale status | head -n 1)"
                echo -e "My Tailscale IP: ${KUNING}$(tailscale ip -4)${RESET}"
            else
                echo -e "Tailscale: ${MERAH}Not Installed${RESET}"
            fi

            if [ -f /etc/rinetd.conf ]; then
                echo -e "\n${CYAN}Opened Ports (Forwarding):${RESET}"
                # Display configuration without comments (#) and empty lines
                grep -v "^#" /etc/rinetd.conf | grep -v "^$" 
            fi
            
            echo ""
            echo -e "${KUNING}NOTE: Press ENTER when you are finished viewing.${RESET}"
            read -p "" # This makes the script pause
            ;;
        
        0)
            echo -e "${HIJAU}Exiting...${RESET}"
            exit 0
            ;;
        *)
            echo -e "${MERAH}Invalid choice!${RESET}"
            sleep 1
            ;;
    esac
done