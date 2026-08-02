#!/bin/bash
# =========================================================
# CONFIG
# =========================================================
CONTAINER_NAME="ubuntu_vnc"
DATA_DIR="$HOME/vnc_data"
SERVICE_NAME="vnc-auto"

# Check Docker
if ! command -v docker &> /dev/null; then
    sudo apt-get update && sudo apt-get install -y docker.io
fi

while true; do
    clear
    echo "========================================="
    echo "   VNC PANEL (FIREFOX + FILEZILLA)       "
    echo "========================================="
    echo "1. INSTALL / REPAIR"
    echo "2. RESTART SERVICE"
    echo "3. CHECK STATUS"
    echo "4. REMOVE EVERYTHING"
    echo "0. EXIT"
    echo "-----------------------------------------"
    read -p "Select: " OPSI

    case $OPSI in
        1)
            echo "🔥 Stopping old service..."
            sudo systemctl stop $SERVICE_NAME >/dev/null 2>&1
            sudo systemctl disable $SERVICE_NAME >/dev/null 2>&1
            rm -f /usr/local/bin/start-vnc-custom.sh

            # Check whether the container needs to be recreated?
            if [ ! "$(docker ps -a -q -f name=^${CONTAINER_NAME}$)" ]; then
                echo "📦 Creating New Container..."
                
                # --- NEW LOGIC: AUTOMATIC KVM DETECTION ---
                KVM_ARGS=""
                if [ -e /dev/kvm ]; then
                    echo "🚀 KVM Found! Enabling Hardware Acceleration..."
                    KVM_ARGS="--device /dev/kvm --cap-add NET_ADMIN"
                else
                    echo "⚠️  /dev/kvm not found. Running in normal mode..."
                fi
                # -----------------------------------------

                docker run -d --name $CONTAINER_NAME \
                    --restart always \
                    $KVM_ARGS \
                    -p 6080:80 \
                    -e RESOLUTION=1200x580 \
                    -v /dev/shm:/dev/shm \
                    -v "$DATA_DIR":/root \
                    dorowu/ubuntu-desktop-lxde-vnc >/dev/null
                
                echo "⏳ Installing Applications (FileZilla & Firefox)..."
                echo "⏳ This process may take 2-3 minutes..."

                # Install Script: Remove Chrome -> Install FileZilla -> Install Firefox
                docker exec -t $CONTAINER_NAME /bin/bash -c '
                    # 1. REMOVE CHROME
                    echo "🧹 Removing Google Chrome..."
                    rm -f /etc/apt/sources.list.d/google-chrome.list
                    apt-get update --allow-insecure-repositories || true
                    apt-get purge -y google-chrome-stable google-chrome-stable-sound || true
                    apt-get autoremove -y

                    # 2. PREPARE TOOLS
                    apt-get install -y wget gnupg nano procps ca-certificates apt-transport-https software-properties-common

                    # 3. INSTALL FILEZILLA
                    echo "📂 Installing FileZilla..."
                    add-apt-repository universe -y
                    apt-get update
                    apt-get install -y filezilla

                    # 4. INSTALL FIREFOX (GPG Fix)
                    echo "🦊 Installing Firefox..."
                    apt-get remove firefox firefox-esr -y >/dev/null 2>&1
                    install -d -m 0755 /etc/apt/keyrings
                    wget --no-check-certificate -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | tee /etc/apt/keyrings/mozilla.gpg > /dev/null
                    echo "deb [signed-by=/etc/apt/keyrings/mozilla.gpg] https://packages.mozilla.org/apt mozilla main" | tee /etc/apt/sources.list.d/mozilla.list > /dev/null
                    echo -e "Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000" > /etc/apt/preferences.d/mozilla
                    apt-get update
                    apt-get install -y firefox
                    mkdir -p /root/.mozilla/firefox
                    
                    # Pre-load Firefox so the configuration folder is created
                    timeout 5s firefox --headless >/dev/null 2>&1
                '
            else
                echo "✅ Container already exists. Continuing with Autostart setup..."
            fi

            echo "⚙️  Creating Auto-Start Script (Detached Mode)..."
            cat <<EOF > /usr/local/bin/start-vnc-custom.sh
#!/bin/bash
docker start $CONTAINER_NAME
sleep 15
# Run Firefox in the background when VNC starts
docker exec -d $CONTAINER_NAME /bin/bash -c "export DISPLAY=:1 && firefox --no-sandbox"
EOF
            chmod +x /usr/local/bin/start-vnc-custom.sh

            echo "⚙️  Installing Systemd Service..."
            cat <<EOF | sudo tee /etc/systemd/system/$SERVICE_NAME.service
[Unit]
Description=Auto Start VNC Firefox + FileZilla Installed
After=docker.service network.target
Requires=docker.service

[Service]
Type=oneshot
ExecStart=/bin/bash /usr/local/bin/start-vnc-custom.sh
RemainAfterExit=yes
User=root

[Install]
WantedBy=multi-user.target
EOF

            echo "🔄 Enabling Service..."
            sudo systemctl daemon-reload
            sudo systemctl enable $SERVICE_NAME
            sudo systemctl start $SERVICE_NAME
            
            echo "✅ DONE! Chrome removed, FileZilla installed."
            echo "👉 Firefox will open automatically."
            read -p "Press Enter..."
            ;;

        2)
            echo "🔄 Restarting Service..."
            sudo systemctl restart $SERVICE_NAME
            echo "✅ Service Restarted."
            read -p "Press Enter..."
            ;;
        3)
            sudo systemctl status $SERVICE_NAME
            read -p "Press Enter..."
            ;;
        4)
            echo "🗑️ Removing Everything..."
            sudo systemctl stop $SERVICE_NAME
            sudo systemctl disable $SERVICE_NAME
            rm -f /etc/systemd/system/$SERVICE_NAME.service
            rm -f /usr/local/bin/start-vnc-custom.sh
            docker rm -f $CONTAINER_NAME
         
            echo "✅ Cleaned up."
            read -p "Press Enter..."
            ;;
        0)
            exit 0
            ;;
    esac
done