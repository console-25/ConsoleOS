#!/bin/bash

echo "Starting installation process..."

# 1. Update system and install basic packages
apt update -y
apt install -y wget python3 curl sudo

# 2. Install NVM and Node.js version 24
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install 24

# Check versions to make sure installation was successful
echo "Node.js and NPM versions:"
node -v
nvm current
npm -v

# 3. Setup Systemctl replacement (For Containers/VPS environments that don't support systemd)
curl -o /bin/systemctl https://raw.githubusercontent.com/gdraheim/docker-systemctl-replacement/master/files/docker/systemctl3.py
chmod +x /bin/systemctl

# 4. Install PufferPanel
curl -s https://packagecloud.io/install/repositories/pufferpanel/pufferpanel/script.deb.sh | bash
apt-get install pufferpanel -y

# 5. Start PufferPanel
systemctl enable pufferpanel
systemctl start pufferpanel

# 6. Create PufferPanel Admin Account
pufferpanel user add --name manzxd --password manzxd --email manzxd@gmail.com --admin

echo "[CONSOLEOS] PufferPanel and Node.js installation is complete!"