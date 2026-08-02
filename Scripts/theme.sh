#!/bin/bash

# ==========================================
# PTERODACTYL THEME INSTALLER
# Created by Console
# ==========================================

# 1. Color Definitions
TEBAL='\033[1m'
RESET='\033[0m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'

# 2. Banner Function
banner() {
    clear
    echo -e "${CYAN}==========================================${RESET}"
    echo -e "${YELLOW}       PTERODACTYL THEME INSTALLER       ${RESET}"
    echo -e "${CYAN}==========================================${RESET}"
    echo -e "        ${TEBAL}Created by Console${RESET}"
    echo -e "${CYAN}==========================================${RESET}"
    echo ""
}

# 3. Helper Function to Run External Scripts
jalankan_script() {
    local url="$1"
    echo -e "\n${YELLOW}🔄 Downloading and running script...${RESET}"
    
    # Bash <(curl) technique so no temporary file needs to be saved
    if bash <(curl -fsSL "$url"); then
        echo -e "${GREEN}✅ Script finished running.${RESET}"
    else
        echo -e "${RED}❌ Failed to run the script from the specified URL.${RESET}"
    fi
}

# 4. Main Theme Installation Function
pasang_tema() {
    while true; do
        banner
        echo -e "${TEBAL}SELECT THEME:${RESET}"
        echo -e " [1] Nebula Theme"
        echo -e " [2] Euphoria Theme (via Blueprint)"
        echo -e " [3] Darkenate Theme"
        echo -e " [4] Stellar Theme"
        echo -e " [5] Other Theme"
        echo -e " [6] Nook Theme"
        echo -e " [7] Arix Theme (v1.3.1)"
        echo -e " [0] Exit"
        echo -e "${CYAN}------------------------------------------${RESET}"
        read -p "Enter Choice [0-4]: " t

        case $t in
            1)
                jalankan_script "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/change%20theme.sh"
                read -p "Press Enter to return..."
                ;;
            2)
                # Check Blueprint first
                if ! command -v blueprint &> /dev/null; then
                    echo -e "\n${RED}[ERROR] Blueprint is not installed!${RESET}"
                    echo "The Euphoria Theme requires the 'blueprint' framework."
                    read -p "Press Enter to return..."
                    continue
                fi

                echo -e "\n${YELLOW}🔄 Installing Euphoria Theme...${RESET}"
                cd /var/www/pterodactyl || return
                
                # Download & Install
                if curl -fsSLO "https://github.com/manz4vps/DockerOS/raw/refs/heads/main/Scrip/euphoriatheme.blueprint"; then
                    blueprint -i euphoriatheme.blueprint
                    rm -f euphoriatheme.blueprint # Remove the raw file after installation
                    echo -e "${GREEN}✅ Euphoria Theme installed successfully.${RESET}"
                else
                    echo -e "${RED}❌ Failed to download the blueprint file.${RESET}"
                fi
                read -p "Press Enter to return..."
                ;;
            3) 
                # Check Blueprint first
                if ! command -v blueprint &> /dev/null; then
                    echo -e "\n${RED}[ERROR] Blueprint is not installed!${RESET}"
                    echo "The Darkenate Theme requires the 'blueprint' framework."
                    read -p "Press Enter to return..."
                    continue
                fi

                echo -e "\n${YELLOW}🔄 Installing Darkena5e Theme...${RESET}"
                cd /var/www/pterodactyl || return
                
                # Download & Install
                if curl -fsSLO "https://github.com/console-25/ConsoleOS/raw/refs/heads/main/Scripts/darkenate.blueprint"; then
                    blueprint -i darkenate.blueprint
                    rm -f darkenate.blueprint # Remove the raw file after installation
                    echo -e "${GREEN}✅ Darkenate Theme installed successfully.${RESET}"
                else
                    echo -e "${RED}❌ Failed to download the blueprint file.${RESET}"
                fi
                read -p "Press Enter to return..."
                ;;
            4)  
                jalankan_script "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/theme-stellar.sh"
                read -p "Press Enter to return..."
                ;;
            5)
                jalankan_script "https://github.com/console-25/addon-blueprint/raw/refs/heads/main/tema/install-tema.sh"
                read -p "Press Enter to return..."
                ;;
            6)
                jalankan_script "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/NookTheme.sh"
                read -p "Press Enter to return..."
                ;;
            7)  
                jalankan_script "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/theme-arix-v1.3.1.sh"
                read -p "Press Enter to return..."
                ;;
            0)
                echo -e "${GREEN}Thank you.${RESET}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid choice!${RESET}"
                sleep 1
                ;;
        esac
    done
}

# 5. Execute Script
pasang_tema