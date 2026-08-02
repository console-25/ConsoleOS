#!/bin/bash
# ==================================================
# STELLAR THEME AUTO INSTALLER (MANZ-FIXED)
# Based on User Experience (Bug Fixes & Optimized)
# ==================================================

# ---------------- CHECK ROOT ----------------
if [ "$EUID" -ne 0 ]; then
  echo -e "\e[1;31mSTOP! Must Run as Root (sudo -i)\e[0m"
  exit 1
fi

# ---------------- COLORS & UI ----------------
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
RESET="\033[0m"

banner(){
clear
echo -e "${BLUE}=============================================${RESET}"
echo -e "${GREEN}    STELLAR THEME INSTALLER | BY MANZXD    ${RESET}"
echo -e "${BLUE}=============================================${RESET}"
echo -e "${YELLOW}⚡ Features: Auto Build, Bug Fix, Anti Error 500${RESET}"
sleep 2
}

step(){ echo -e "\n${BLUE}➜ $1${RESET}"; }

# ---------------- START ----------------
banner

# 1. DOWNLOAD & EXTRACT THEME
step "Downloading & Extracting Theme..."
# Move directly to the panel folder
cd /var/www/pterodactyl 

# Remove old file if it exists
rm -f Stellar-v3.4.1.zip
wget -O Stellar-v3.4.1.zip "https://github.com/manz4vps/DockerOS/raw/refs/heads/main/Scrip/Stellar-v3.4.1.zip"

echo -e "${YELLOW}Extracting files...${RESET}"
unzip -o Stellar-v3.4.1.zip
# Immediately remove the zip file after extraction so storage doesn't get full
rm -f Stellar-v3.4.1.zip

# 2. INSTALL NODEJS & YARN
step "Installing NodeJS & Yarn..."
apt-get install -y curl

# Using Node 20.x because it has proven to be the most stable for Pterodactyl builds currently
curl -sL https://deb.nodesource.com/setup_20.x | sudo -E bash -
apt-get install -y nodejs
npm install -g yarn

# 3. BUILD PREPARATION (FIX BUG & DEPENDENCIES)
step "Fixing Coding Bugs & Installing Libraries..."
yarn add react-feather

echo -e "${YELLOW}Fixing VariableBox.tsx bug...${RESET}"
# Check if the file exists before modifying the code to avoid an error message
if [ -f "resources/scripts/components/server/startup/VariableBox.tsx" ]; then
    sed -i 's/defaultValue={variable.serverValue}/defaultValue={variable.serverValue || ""}/g' resources/scripts/components/server/startup/VariableBox.tsx
fi

# 4. BUILD PROCESS
step "Building Assets (Production Build)..."
echo -e "${YELLOW}This may take a while, just wait...${RESET}"

export NODE_OPTIONS=--openssl-legacy-provider
yarn build:production

# 5. FINALIZATION (DATABASE & PERMISSIONS)
step "Cleaning Error 500 & Fixing Database..."
php artisan migrate --force
php artisan view:clear
php artisan config:clear

# Fix file permissions overall without forgetting hidden files such as .env
chown -R www-data:www-data /var/www/pterodactyl
chmod -R 755 storage bootstrap/cache

# ---------------- COMPLETE ----------------
echo -e "\n${GREEN}=============================================${RESET}"
echo -e "${GREEN}✅ THEME INSTALLED SUCCESSFULLY!${RESET}"
echo -e "${GREEN}=============================================${RESET}"
echo -e "Please check your Pterodactyl Panel."
echo -e "🎉 Thank you for using this script!!"
echo -e "${BLUE}=============================================${RESET}"