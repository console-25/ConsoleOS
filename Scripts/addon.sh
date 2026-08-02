#!/bin/bash

# ==========================================
# PTERODACTYL ADDON INSTALLER (DIRECT LINK)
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
    echo -e "${YELLOW}        AUTO INSTALLER ADDON PANEL        ${RESET}"
    echo -e "${CYAN}==========================================${RESET}"
    echo -e "         ${TEBAL}Created by Console${RESET}"
    echo -e "${CYAN}==========================================${RESET}"
    echo ""
}

# 3. Direct Install Function (Using Link & File Name)
install_direct() {
    local url="$1"
    local filename="$2"
    
    echo -e "\n${YELLOW}🔄 Downloading: ${CYAN}$filename${RESET}..."
    
    # Download File using Direct Link
    # -L to follow redirect, -o to save with a specific name
    if curl -L -o "$filename" "$url"; then
        echo -e "${GREEN}⬇️ Download complete. Installing blueprint...${RESET}"
        
        # Install via Blueprint
        if blueprint -i "$filename"; then
            echo -e "${GREEN}✅ Successfully installed: $filename${RESET}"
            rm -f "$filename" # Delete raw file
        else
            echo -e "${RED}❌ Failed to install (Blueprint Error): $filename${RESET}"
            # Do not delete the file if there is an error, so it can be checked manually
        fi
    else
        echo -e "${RED}❌ Failed to download from that link!${RESET}"
    fi
    
    echo ""
}

# 4. Main Addon Menu Function
install_addon_panel() {
    # Check Blueprint
    if ! command -v blueprint &> /dev/null; then
        echo -e "${RED}[ERROR] Blueprint Framework is not installed yet!${RESET}"
        exit 1
    fi

    # Check Directory
    if [ -d "/var/www/pterodactyl" ]; then
        cd /var/www/pterodactyl || return
    else
        echo -e "${RED}[ERROR] Pterodactyl folder not found.${RESET}"
        exit 1
    fi

    while true; do
        banner
        echo -e "${TEBAL}SELECT ADDON TO INSTALL:${RESET}"
        echo -e "${CYAN}[1]${RESET} MC Plugins"
        echo -e "${CYAN}[2]${RESET} MC Player Manager"
        echo -e "${CYAN}[3]${RESET} Loader (Loading Screen)"
        echo -e "${CYAN}[4]${RESET} Server Backgrounds"
        echo -e "${CYAN}[5]${RESET} Simple Favicons"
        echo -e "${CYAN}[6]${RESET} Startup Changer"
        echo -e "${CYAN}[7]${RESET} Subdomains"
        echo -e "${CYAN}[8]${RESET} Version Changer"
        echo -e "${CYAN}[9]${RESET} HuxRegister"
        echo -e "${CYAN}[10]${RESET} ServerProperties (UI)"
        echo -e "${CYAN}[11]${RESET} Recolor"
        echo -e "${CYAN}----------------------------------${RESET}"
        echo -e "${GREEN}[12] 🔥 INSTALL ALL (ALL 9 ADDONS)${RESET}"
        echo -e "${RED}[0] 🔙 BACK${RESET}"
        echo ""
        
        # NEW USAGE TIP
        echo -e "${YELLOW}Tip: You can select multiple at once, separate them with spaces.${RESET}"
        echo -e "${YELLOW}Example: 1 4 5${RESET}"
        read -p "Enter Choice: " opts

        # Using a loop to process more than 1 choice
        for opt in $opts; do
            case $opt in
                1)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/mcplugins.blueprint"
                    FILE="mcplugins.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                2)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/sagaminecraftplayermanager.blueprint"
                    FILE="sagaminecraftplayermanager.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                3)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/loader.blueprint"
                    FILE="loader.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                4)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/serverbackgrounds.blueprint"
                    FILE="serverbackgrounds.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                5)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/simplefavicons.blueprint"
                    FILE="simplefavicons.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                6)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/startupchanger.blueprint"
                    FILE="startupchanger.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                7)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/subdomains.blueprint"
                    FILE="subdomains.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                8)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/versionchanger.blueprint"
                    FILE="versionchanger.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                9)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/huxregister.blueprint"
                    FILE="huxregister.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                10)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/sagaserverpropertiesui.blueprint"
                    FILE="sagaserverpropertiesui.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                11)
                    LINK="https://github.com/console-25/ConsoleOS/refs/heads/main/Script/recolor.blueprint"
                    FILE="recolor.blueprint"
                    install_direct "$LINK" "$FILE"
                    ;;
                12)
                    echo -e "\n${YELLOW}🚀 LET'S INSTALL EVERYTHING...${RESET}"
                    
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/mcplugins.blueprint" "mcplugins.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/sagaminecraftplayermanager.blueprint" "sagaminecraftplayermanager.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/loader.blueprint" "loader.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/serverbackgrounds.blueprint" "serverbackgrounds.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/simplefavicons.blueprint" "simplefavicons.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/startupchanger.blueprint" "startupchanger.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/subdomains.blueprint" "subdomains.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/versionchanger.blueprint" "versionchanger.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/huxregister.blueprint" "huxregister.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/sagaserverpropertiesui.blueprint" "sagaserverpropertiesui.blueprint"
                    install_direct "https://github.com/console-25/ConsoleOS/refs/heads/main/Script/recolor.blueprint" "recolor.blueprint"
                    
                    echo -e "\n${GREEN}✅ ALL PROCESSES COMPLETED!${RESET}"
                    ;;
                0)
                    echo -e "${GREEN}Okay, going back...${RESET}"
                    break 2 # Exit both the for loop and while loop
                    ;;
                *)
                    echo -e "${RED}Choice [$opt] is invalid! Skipping...${RESET}"
                    sleep 1
                    ;;
            esac
        done
        
        # Only ask for Enter at the end after all selected addons have finished installing
        if [[ "$opts" != "0" ]]; then
            echo ""
            read -p "Press Enter to continue/back to the menu..."
        fi
    done
}

# 5. Execution
install_addon_panel