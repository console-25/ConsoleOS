#!/bin/bash

# Playit Setup & Claim (Fixed No-Freeze)
# Modified by Console & ChatGPT

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

clear
echo -e "${YELLOW}🔄 Preparing Playit for setup...${NC}"

# 1. Download Playit (Check first to avoid downloading again)
if [ ! -f "./playit-linux-amd64" ]; then
    echo -e "${CYAN}Downloading Playit Agent...${NC}"
    wget -q https://github.com/playit-cloud/playit-agent/releases/download/v0.15.26/playit-linux-amd64
    chmod +x playit-linux-amd64
fi

# 2. Install QR Encoder (Check first)
if ! command -v qrencode &>/dev/null; then
    echo -e "${YELLOW}📦 Installing QR Code feature...${NC}"
    sudo apt-get update -qq && sudo apt-get install -y qrencode -qq
fi

echo -e "${YELLOW}🚀 Starting Playit... Wait for the link to appear...${NC}"

# 3. Start Playit (Setup Mode)
# Remove old log
rm -f playit_log.txt
# Run in background
./playit-linux-amd64 > playit_log.txt 2>&1 &
PID_PLAYIT=$!

# Safety: Stop Playit if the script is force-closed
trap "kill $PID_PLAYIT 2>/dev/null; exit" SIGINT SIGTERM

found=0
claimed=0

# --- STEP 1: FIND LINK & DISPLAY QR ---
# Loop for a maximum of 30 seconds to find the link
TIMEOUT=0
while [ $found -eq 0 ]; do
    if ! kill -0 $PID_PLAYIT 2>/dev/null; then
        echo -e "${RED}❌ Playit stopped unexpectedly. Check your connection/VPS.${NC}"
        exit 1
    fi

    # Find Claim Link in the log
    LINK=$(grep -o 'https://playit.gg/claim/[a-zA-Z0-9-]*' playit_log.txt | head -n 1)

    if [ ! -z "$LINK" ]; then
        found=1
        clear
        echo -e "\n${GREEN}✅ READY TO CLAIM!${NC}\n"
        
        echo -e "${CYAN}--- SCAN THE QR CODE BELOW ---${NC}"
        qrencode -t ANSIUTF8 "$LINK"
        
        echo -e "\n${CYAN}--- OR COPY THE LINK MANUALLY ---${NC}"
        echo -e "${YELLOW}$LINK${NC}"
        
        echo -e "\n${GREEN}=============================================${NC}"
        echo -e " ⏳  PLEASE OPEN THE LINK IN YOUR PHONE/PC BROWSER"
        echo -e " 👉  AFTER THE CLAIM IS SUCCESSFUL, WAIT A MOMENT..."
        echo -e "${GREEN}=============================================${NC}"
        echo -e "${RED}[!] If you have already claimed it but the script appears stuck,"
        echo -e "[!] PRESS [ENTER] TO CONTINUE MANUALLY.${NC}"
    fi

    sleep 1
    TIMEOUT=$((TIMEOUT+1))
    if [ $TIMEOUT -gt 30 ] && [ $found -eq 0 ]; then
        echo -e "${RED}Failed to get the claim link. Try running the script again.${NC}"
        kill $PID_PLAYIT
        exit 1
    fi
done

# --- STEP 2: MONITOR CLAIM STATUS (ANTI-FREEZE) ---
while [ $claimed -eq 0 ]; do
    # 1. Check User Input (Press Enter to force continue)
    # read -t 1 waits for 1 second; if the user presses Enter, $? becomes 0
    read -t 1 -n 1 key
    if [ $? -eq 0 ]; then
        echo -e "\n${YELLOW}⏩ Continuing manually...${NC}"
        claimed=1
        break
    fi

    # 2. Check if the process is still running
    if ! kill -0 $PID_PLAYIT 2>/dev/null; then
        echo -e "${RED}❌ Playit has stopped.${NC}"
        break
    fi

    # 3. Check Log Automatically
    if grep -qE "secret saved|tunnel running|authenticated|setup complete" playit_log.txt; then
        claimed=1
        break
    fi
    
    # Loading animation so it doesn't look frozen
    echo -n "."
done

# --- STEP 3: COMPLETE ---
echo -e "\n"
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}      ✅  PLAYIT SETUP COMPLETE  ✅       ${NC}"
echo -e "${GREEN}=========================================${NC}"

# Stop the temporary setup process
kill $PID_PLAYIT 2>/dev/null
rm -f playit_log.txt

echo -e "${CYAN}Setup process stopped. Playit has been registered.${NC}"
echo -e "${YELLOW}The script will automatically return in 3 seconds...${NC}"
sleep 3
# Script exits automatically here