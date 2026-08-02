#!/bin/bash

# ==========================================
# Color Variables to make the terminal look cooler
# ==========================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}==========================================${NC}"
echo -e "${YELLOW}   CODESPACE OS SWITCHER + AUTO INSTALL   ${NC}"
echo -e "${CYAN}==========================================${NC}"
echo -e "1. Debian 11    ${GREEN}(Lightest)${NC}"
echo -e "2. Ubuntu 22.04 ${BLUE}(Classic LTS)${NC}"
echo -e "3. Ubuntu 24.04 ${BLUE}(Modern & Stable LTS)${NC}"
echo -e "4. Ubuntu 26.04 ${GREEN}(Latest LTS)${NC}"
echo -e "${CYAN}==========================================${NC}"
read -p "Select OS number (1-4): " pilihan

# Create the .devcontainer folder if it does not already exist
mkdir -p .devcontainer

case $pilihan in
  1)
    OS_IMAGE="mcr.microsoft.com/devcontainers/base:bullseye"
    OS_NAME="Debian 11"
    ;;
  2)
    OS_IMAGE="mcr.microsoft.com/devcontainers/base:ubuntu-22.04"
    OS_NAME="Ubuntu 22.04"
    ;;
  3)
    OS_IMAGE="mcr.microsoft.com/devcontainers/base:ubuntu-24.04"
    OS_NAME="Ubuntu 24.04"
    ;;
  4)
    OS_IMAGE="mcr.microsoft.com/devcontainers/base:ubuntu-26.04"
    OS_NAME="Ubuntu 26.04 LTS"
    ;;
  *)
    echo -e "\n${RED}❌ Invalid choice! Run the script again and select a number from 1-4.${NC}\n"
    exit 1
    ;;
esac

# List of packages to install automatically
PACKAGES="unzip openssh-client git qemu-system-x86 qemu-utils sudo genisoimage cloud-utils"

# Write the devcontainer.json file with Docker-in-Docker enabled
cat <<EOF > .devcontainer/devcontainer.json
{
    "name": "$OS_NAME + Docker",
    "image": "$OS_IMAGE",
    "features": {
        "ghcr.io/devcontainers/features/docker-in-docker:2": {}
    },
    "postCreateCommand": "sudo apt-get update && sudo apt-get install -y $PACKAGES"
}
EOF

# Success output
echo ""
echo -e "${GREEN}✅ SUCCESS! ${YELLOW}$OS_NAME + Docker${GREEN} configuration is ready.${NC}"
echo -e "📦 ${CYAN}Automatic packages :${NC} unzip, ssh, git, qemu, sudo, cdrkit(genisoimage), cloud-utils."
echo -e "🐳 ${CYAN}Additional feature :${NC} Docker-in-Docker (Enabled)"
echo -e "${CYAN}------------------------------------------${NC}"
echo -e "${YELLOW}Now there is one MANUAL step (only required once):${NC}"
echo -e "1. Click the ${BLUE}⚙️ Gear icon${NC} in the bottom-left corner."
echo -e "2. Select ${BLUE}'Command Palette...'${NC} or press ${YELLOW}Ctrl+Shift+P / Cmd+Shift+P${NC}."
echo -e "3. Type ${GREEN}'Rebuild'${NC} and select ${GREEN}'Codespaces: Rebuild Container'${NC}."
echo -e "4. You MUST select ${RED}'Full Rebuild'${NC}."
echo -e "${CYAN}==========================================${NC}"
echo ""