#!/bin/bash

# ==================================================
# AUTO INSTALLER ARIX THEME v1.3.1 - MANZ4VPS
# ==================================================

RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'
BOLD='\033[1m'

PTERO_DIR="/var/www/pterodactyl"

# Check Root Access
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}This script must be run as root (use sudo -i).${RESET}" 
   exit 1
fi

# Check Pterodactyl Folder
if [ ! -d "$PTERO_DIR" ]; then
    echo -e "${RED}Pterodactyl folder ($PTERO_DIR) was not found.${RESET}"
    exit 1
fi

clear
echo -e "${CYAN}======================================================${RESET}"
echo -e "${GREEN}${BOLD}     AUTO INSTALLER ARIX THEME v1.3.1 | BY MANZXD    ${RESET}"
echo -e "${CYAN}======================================================${RESET}"
echo -e "${YELLOW}Make sure the panel has been restored/default before continuing!${RESET}\n"

cd "$PTERO_DIR" || exit

echo -e "${CYAN}[1/6] Downloading Arix v1.3.1 files from GitHub...${RESET}"
DOWNLOAD_URL="https://raw.githubusercontent.com/manz4vps/DockerOS/main/Scrip/arix-v1.3.1.zip"
wget -qO arix-v1.3.1.zip "$DOWNLOAD_URL"

if [ ! -f "arix-v1.3.1.zip" ]; then
    echo -e "${RED}❌ Failed to download arix-v1.3.1.zip! Check your connection or repository link.${RESET}"
    exit 1
fi

echo -e "\n${CYAN}[2/6] Extracting and organizing folder structure...${RESET}"
apt-get install -y unzip > /dev/null 2>&1
unzip -qo arix-v1.3.1.zip

if [ -d "pterodactyl" ]; then
    cp -r pterodactyl/* ./
fi

rm -rf pterodactyl unlocked-docs-page readme.html readme.md readme.txt arix-v1.3.1.zip

echo -e "\n${CYAN}[3/6] Ensuring NodeJS & Yarn are installed...${RESET}"
apt-get install -y curl > /dev/null 2>&1
curl -fsSL https://deb.nodesource.com/setup_20.x | bash - > /dev/null 2>&1
apt-get install -y nodejs > /dev/null 2>&1
npm i -g yarn > /dev/null 2>&1
yarn install > /dev/null 2>&1

echo -e "\n${CYAN}[4/6] Running Arix Installation & Build (LONG PROCESS)...${RESET}"
echo -e "${YELLOW}⚠️ Do not close the terminal, wait until the process is complete! ⚠️${RESET}"
export NODE_OPTIONS=--openssl-legacy-provider 
# THIS IS THE CORRECT ONE: directly execute the installation so it builds automatically
echo -e "yes\n0" | php artisan arix install

echo -e "\n${CYAN}[5/6] Synchronizing database & cache...${RESET}"
yarn build:production
php artisan migrate --force
php artisan view:clear
php artisan optimize:clear
php artisan optimize

echo -e "\n${CYAN}[6/6] Fixing file permissions (Fix Nginx/Apache 500 Error)...${RESET}"
chown -R www-data:www-data /var/www/pterodactyl
chmod -R 755 storage bootstrap/cache

echo -e "\n${GREEN}======================================================${RESET}"
echo -e "${GREEN}${BOLD}✅ ARIX THEME v1.3.1 INSTALLATION COMPLETE!${RESET}"
echo -e "${GREEN}======================================================${RESET}"
echo -e "Please refresh your Pterodactyl panel website."
echo -e "Have a good day! 🚀\n"