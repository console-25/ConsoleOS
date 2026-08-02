#!/bin/bash

# --- COLOR & STYLE CONFIGURATION ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- BOLD & COOL LOGO FUNCTION ---
show_logo() {
    clear
    # ASCII Logo Section (Cyan Bold)
    echo -e "${CYAN}${BOLD}"
    cat << "EOF"
 ██████╗████████╗██████╗ ██╗     ██████╗  █████╗ ███╗   ██╗███████╗██╗     
██╔════╝╚══██╔══╝██╔══██╗██║     ██╔══██╗██╔══██╗████╗  ██║██╔════╝██║     
██║        ██║   ██████╔╝██║     ██████╔╝███████║██╔██╗ ██║█████╗  ██║     
██║        ██║   ██╔══██╗██║     ██╔═══╝ ██╔══██║██║╚██╗██║██╔══╝  ██║     
╚██████╗   ██║   ██║  ██║███████╗██║     ██║  ██║██║ ╚████║███████╗███████╗
 ╚═════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝     ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝
EOF
    echo -e "${NC}"
    
    # Footer Credit Section (Custom console-25)
    echo -e "${YELLOW}==============================================================${NC}"
    echo -e "${GREEN}    OFFICIAL SCRIPT | WEB INSTALLER (SAFE MODE/NO WIPE)       ${NC}"
    echo -e "${YELLOW}==============================================================${NC}"
    echo -e "${CYAN}        SPECIAL FOR CLOUDFLARE TUNNEL (PORT 8081)             ${NC}"
    echo ""
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}${BOLD}[ERROR] Failed! This script must be run as root.${NC}" 
   exit 1
fi

# Display Logo
show_logo

# --- USER INPUT ---
echo -e "${BOLD}Please enter the following data:${NC}"
read -p "Enter Dashboard Domain (example: billing.domain.com): " DOMAIN
read -p "Create Database Password (New/Old): " DBPASS
echo ""
echo -e "${YELLOW}Ready! Repair/installation process starting...${NC}"
sleep 2

# --- OS DETECTION ---
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
fi

# Initial update (Safe to run again)
apt update -y
apt install -y curl git zip unzip tar lsb-release ca-certificates apt-transport-https software-properties-common gnupg mariadb-server nginx redis-server

# --- PHP SETUP (AUTO DETECT) ---
if [[ "$DISTRO" == "debian" ]]; then
    wget -O /etc/apt/trusted.gpg.d/php.gpg https://packages.sury.org/php/apt.gpg
    echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/php.list
elif [[ "$DISTRO" == "ubuntu" ]]; then
    LC_ALL=C.UTF-8 add-apt-repository -y ppa:ondrej/php
fi
apt update -y
apt install -y php8.3 php8.3-{common,cli,gd,mysql,mbstring,bcmath,xml,fpm,curl,zip,intl,redis}

# --- INSTALL COMPOSER ---
echo -e "${YELLOW}Checking Composer...${NC}"
if ! command -v composer &> /dev/null; then
    curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
fi

# --- DATABASE SETUP (SAFE MODE) ---
# Using IF NOT EXISTS so the old database is not deleted
echo -e "${YELLOW}Database Setup (Without Deleting Old Data)...${NC}"
mysql -e "CREATE USER IF NOT EXISTS 'ctrlpaneluser'@'127.0.0.1' IDENTIFIED BY '$DBPASS';"
mysql -e "CREATE DATABASE IF NOT EXISTS ctrlpanel;"
mysql -e "GRANT ALL PRIVILEGES ON ctrlpanel.* TO 'ctrlpaneluser'@'127.0.0.1';"
mysql -e "FLUSH PRIVILEGES;"

# --- SETUP CTRL PANEL FILES ---
mkdir -p /var/www/ctrlpanel
cd /var/www/ctrlpanel

# Check whether the folder already has contents?
if [ ! -f "artisan" ]; then
    echo -e "${YELLOW}Folder is empty, downloading CtrlPanel...${NC}"
    git clone https://github.com/Ctrlpanel-gg/panel.git ./
    echo -e "${YELLOW}Installing Vendor (Composer)...${NC}"
    COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader --quiet
    
    echo -e "${YELLOW}Creating new .env file...${NC}"
    cp .env.example .env
else
    echo -e "${YELLOW}CtrlPanel files already exist, skipping download & composer installation...${NC}"
    echo -e "${YELLOW}(If you want to update manually, run 'git pull' yourself)${NC}"
fi

# --- SETUP ENV & KEY (OVERWRITE CONFIG) ---
# We update the .env config so the Nginx/Domain settings are correct
echo -e "${YELLOW}Updating Environment (.env)...${NC}"
# If the .env file does not exist (strange case), copy it first
if [ ! -f ".env" ]; then cp .env.example .env; fi

sed -i "s|APP_URL=http://localhost|APP_URL=https://$DOMAIN|" .env
sed -i "s/DB_HOST=127.0.0.1/DB_HOST=127.0.0.1/" .env
sed -i "s/DB_PORT=3306/DB_PORT=3306/" .env
sed -i "s/DB_DATABASE=ctrlpanel/DB_DATABASE=ctrlpanel/" .env
sed -i "s/DB_USERNAME=root/DB_USERNAME=ctrlpaneluser/" .env
sed -i "s/DB_PASSWORD=/DB_PASSWORD=$DBPASS/" .env

# Generate key only if a key does not already exist (so sessions don't get logged out)
if ! grep -q "APP_KEY=base64" .env; then
    php artisan key:generate
fi
php artisan storage:link

# --- PERMISSION FIX (ALWAYS RUN TO BE SAFE) ---
echo -e "${YELLOW}Fixing Folder Permissions...${NC}"
chmod -R 775 storage bootstrap/cache
chown -R www-data:www-data /var/www/ctrlpanel

# --- NGINX CONFIGURATION (PORT 8081) ---
echo -e "${YELLOW}Configuring Nginx (Port 8081)...${NC}"
rm /etc/nginx/sites-enabled/default 2>/dev/null
rm /etc/nginx/sites-enabled/ctrlpanel.conf 2>/dev/null

cat <<EOF > /etc/nginx/sites-available/ctrlpanel.conf
server {
    listen 8081;
    server_name $DOMAIN;
    root /var/www/ctrlpanel/public;
    index index.php;
    
    access_log /var/log/nginx/ctrlpanel.app-access.log;
    error_log  /var/log/nginx/ctrlpanel.app-error.log error;
    client_max_body_size 100m;
    client_body_timeout 120s;
    sendfile off;

    # Cloudflare Headers
    add_header X-Content-Type-Options nosniff;
    add_header X-XSS-Protection "1; mode=block";
    add_header X-Robots-Tag none;
    add_header Content-Security-Policy "frame-ancestors 'self'";
    add_header X-Frame-Options DENY;
    add_header Referrer-Policy same-origin;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param PHP_VALUE "upload_max_filesize = 100M \n post_max_size=100M";
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        include /etc/nginx/fastcgi_params;
    }
}
EOF

ln -s /etc/nginx/sites-available/ctrlpanel.conf /etc/nginx/sites-enabled/ctrlpanel.conf
nginx -t
systemctl restart nginx

# --- QUEUE WORKER ---
echo -e "${YELLOW}Restarting Queue Worker Service...${NC}"
cat <<EOF > /etc/systemd/system/ctrlpanel.service
[Unit]
Description=Ctrlpanel Queue Worker
[Service]
User=www-data
Group=www-data
Restart=always
ExecStart=/usr/bin/php /var/www/ctrlpanel/artisan queue:work --sleep=3 --tries=3
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now ctrlpanel.service

echo ""
echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}       SAFE MODE FINISHED! CONTINUE IN BROWSER       ${NC}"
echo -e "${GREEN}==================================================${NC}"
echo -e "Now open: https://$DOMAIN"
echo -e "Then follow these steps:"
echo -e "1. Click Next."
echo -e "2. Enter Database Password: $DBPASS"
echo -e "3. Click Next (Hopefully the database connects successfully)."
echo -e "4. Continue entering the URL & API Key."
echo -e "5. Create an Admin User on the web."
echo ""
echo -e "${CYAN}Note: This script does not delete your old data.${NC}"