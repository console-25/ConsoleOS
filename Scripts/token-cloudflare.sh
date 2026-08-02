#!/bin/bash

# Cloudflared Installer (Tunnel Version)
# Modified request by User | Created by ManzXD

# ==========================================
# 1. TUNNEL TOKEN CONFIGURATION
# ==========================================

# --- MANZ TUNNEL ---
tun_man="eyJhIjoiNjkxYTIzNWIxYTFiMWYxM2E0NDdiOTUyZTUyYmVhYjUiLCJ0IjoiNDlkMTgwNWEtODc2MS00MWRiLWI1ZTYtYTEyZGJiMWQ4N2U0IiwicyI6Ik0ySXhNbUUyWm1VdE1UWXhNUzAwTWprMExXSmtOVGN0TVdNeU9HTm1PREJrT0RReCJ9"
tun_man_qzz="eyJhIjoiNjkxYTIzNWIxYTFiMWYxM2E0NDdiOTUyZTUyYmVhYjUiLCJ0IjoiNTJhOWRjM2UtMzhiOC00MWYyLTk1N2UtN2Y1NTNlNDgyNzc1IiwicyI6IllUa3pPRGhsWW1JdE5EUTFNUzAwWVdNeExXSTBOalV0WmpaaE1XTmxNV1EwWVRBdyJ9"

# --- DINZ TUNNEL ---
tun_din="eyJhIjoiNjkxYTIzNWIxYTFiMWYxM2E0NDdiOTUyZTUyYmVhYjUiLCJ0IjoiOThlNjIyNTEtNzUxNS00MjIyLWEyZTQtMzAxNWFhMzg4NmI2IiwicyI6IllqQXpOREUzWVRBdE5HSmlNeTAwTkdGaUxXSTVPVGt0TVdKaU56SXlPVEl6WW1NNSJ9"
tun_din_qzz="eyJhIjoiNjkxYTIzNWIxYTFiMWYxM2E0NDdiOTUyZTUyYmVhYjUiLCJ0IjoiZTNiYzY1ZTItOGNlMi00NzU3LTkxOTctMmZiYWI3OGRhZDZjIiwicyI6IlptUXdOakl6TnpBdFpUa3hZaTAwWlRCa0xUa3pOREV0TURKak9XWmtOVEZqT1dFeSJ9"


# ==========================================
# 2. SYSTEM FUNCTIONS & COLORS
# ==========================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

header() {
    clear
    echo -e "${CYAN}==========================================${NC}"
    echo -e "${WHITE}      CLOUDFLARED TUNNEL MANAGER${NC}"
    echo -e "${CYAN}==========================================${NC}"
}

# Install Function (Returns 0 if successful, 1 if failed)
run_install() {
    local label=$1
    local token=$2

    if [[ -z "$token" ]]; then
        echo -e "\n${RED}❌ [ERROR] Token for $label has not been configured!${NC}"
        echo -e "${YELLOW}Please edit this file and enter the token first.${NC}"
        echo ""
        read -p "Press Enter to continue..."
        return 1
    fi

    echo -e "\n${YELLOW}🔄 Processing: $label...${NC}"
    
    # Remove old service if it exists
    sudo cloudflared service uninstall >/dev/null 2>&1
    
    # Install new service
    if sudo cloudflared service install "$token"; then
        echo -e "${GREEN}✅ [SUCCESS] $label installed successfully!${NC}"
        echo -e "${CYAN}Tunnel is now active.${NC}"
        echo ""
        read -p "Press Enter to return..."
        return 0
    else
        echo -e "${RED}❌ [ERROR] Failed to install. Token invalid.${NC}"
        echo ""
        read -p "Press Enter to try again..."
        return 1
    fi
}

# Check whether cloudflared is installed
if ! command -v cloudflared &>/dev/null; then
    echo -e "${RED}Error: cloudflared is not installed.${NC}"
    echo -e "Please install the cloudflared binary first."
    exit 1
fi

# ==========================================
# 3. MAIN MENU
# ==========================================
while true; do
    header
    echo -e " ${YELLOW}1.${NC} Install ${CYAN}MANZ${NC} Tunnel"
    echo -e " ${YELLOW}2.${NC} Install ${CYAN}MANZ-QZZ${NC} Tunnel"
    echo -e "${CYAN}------------------------------------------${NC}"
    echo -e " ${YELLOW}3.${NC} Install ${CYAN}DINZ${NC} Tunnel"
    echo -e " ${YELLOW}4.${NC} Install ${CYAN}DINZ-QZZ${NC} Tunnel"
    echo -e "${CYAN}------------------------------------------${NC}"
    echo -e " ${YELLOW}0.${NC} Exit"
    echo -e "${CYAN}==========================================${NC}"
    read -p "Select Menu [0-4]: " main_opt

    case $main_opt in
        1)
            run_install "Manz Tunnel" "$tun_man"
            ;;
        2)
            run_install "Manz-qzz Tunnel" "$tun_man_qzz"
            ;;
        3)
            run_install "Dinz Tunnel" "$tun_din"
            ;;
        4)
            run_install "Dinz-qzz Tunnel" "$tun_din_qzz"
            ;;
        0)
            echo -e "${GREEN}Thank you. Bye!${NC}"
            exit 0 
            ;;
        *)
            echo -e "${RED}Invalid choice!${NC}"
            sleep 1 
            ;;
    esac
done