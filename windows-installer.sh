#!/bin/bash
shopt -s nullglob

# =========================================================
# MAIN PROGRAM
# =========================================================

while true; do
clear
echo "==================================================="
echo "          VIRTUAL SYSTEM PANEL (CONSOLE)           "
echo "==================================================="
echo "1. Run New Windows"
echo "2. Run Ubuntu Desktop (VNC)"
echo "3. View Active Windows"
echo "4. Enter Windows"
echo "5. Delete Windows"
echo "6. Exit"
echo "========================================="
read -p "Enter your choice (1-6): " SYSTEM

# =========================================================
# MENU 2: UBUNTU DESKTOP VNC (CURL ONE-LINER)
# =========================================================

if [ "$SYSTEM" == "2" ]; then
    echo
    echo "========================================="
    echo "🚀 RUNNING NO-VNC SCRIPT (CONSOLE)..."
    echo "========================================="
    
    # 1. Make sure Curl exists
    if ! command -v curl &> /dev/null; then
        echo "⚠️  Curl not found. Installing..."
        sudo apt-get update >/dev/null
        sudo apt-get install -y curl >/dev/null
    fi

    # 2. Execute Directly (One-Liner)
    clear
    bash <(curl -s https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/install-noVNC.sh)

    # 3. Finished
    echo
    read -p "Press Enter to return to the main menu..."
    continue
fi

# =========================================================
# MENU 1: WINDOWS (DOCKER OS) - REMAINS THE SAME
# =========================================================

if [ "$SYSTEM" == "1" ]; then
    echo
    echo "Select Windows version:"
    echo " Value  | Version                       | Size"
    echo "--------------------------------------"
    echo " 11     | Windows 11 Pro               | 5.4 GB"
    echo " 11l    | Windows 11 LTSC              | 4.2 GB"
    echo " 11e    | Windows 11 Enterprise        | 5.8 GB"
    echo " 10     | Windows 10 Pro               | 5.7 GB"
    echo " 10l    | Windows 10 LTSC              | 4.6 GB"
    echo " 10e    | Windows 10 Enterprise        | 5.2 GB"
    echo " 8e     | Windows 8.1 Enterprise       | 3.7 GB"
    echo " 7e     | Windows 7 Enterprise         | 3.0 GB"
    echo " ve     | Windows Vista Enterprise     | 3.0 GB"
    echo " xp     | Windows XP Professional      | 0.6 GB"
    echo " 2025   | Windows Server 2025          | 5.0 GB"
    echo " 2022   | Windows Server 2022          | 4.7 GB"
    echo " 2019   | Windows Server 2019          | 5.3 GB"
    echo " 2016   | Windows Server 2016          | 6.5 GB"
    echo " 2012   | Windows Server 2012          | 4.3 GB"
    echo " 2008   | Windows Server 2008          | 3.0 GB"
    echo " 2003   | Windows Server 2003          | 0.6 GB"
    echo

    read -p "Enter version value (default: 10l): " VERSION  
    VERSION=${VERSION:-10l}  

    read -p "Enter RDP Username (default: ManzXD): " USERNAME  
    USERNAME=${USERNAME:-ManzXD}  

    read -p "Enter RDP Password (default: ManzXD): " PASSWORD  
    PASSWORD=${PASSWORD:-ManzXD}  

    read -p "Enter RAM (default: 4G): " RAM  
    RAM=${RAM:-4G}  

    read -p "Enter number of CPUs (default: 2): " CPU  
    CPU=${CPU:-2}  

    read -p "Enter primary Disk (default: 20G): " DISK1  
    DISK1=${DISK1:-20G}  

    read -p "Enter secondary Disk (default: 20G): " DISK2  
    DISK2=${DISK2:-20G}  

    YAML_FILE="windows${VERSION}.yml"  

cat > $YAML_FILE <<EOL
version: "3.3"
services:
  windows:
    image: manz4vps/windows
    container_name: windows
    environment:
      VERSION: "$VERSION"
      USERNAME: "$USERNAME"
      PASSWORD: "$PASSWORD"
      RAM_SIZE: "$RAM"
      CPU_CORES: "$CPU"
      DISK_SIZE: "$DISK1"
      DISK2_SIZE: "$DISK2"
    devices:
      - /dev/kvm
      - /dev/net/tun
    cap_add:
      - NET_ADMIN
    ports:
      - 8006:8006
      - 3389:3389/tcp
      - 3389:3389/udp
    stop_grace_period: 2m
EOL

    echo "========================================="  
    echo "File $YAML_FILE successfully created."  
    echo "Running docker-compose..."  
    echo "========================================="  
    sudo docker-compose -f $YAML_FILE up -d  
    echo "Windows is running. Use menu '4' to enter Windows."  
    read -p "Press Enter to return to the menu..."
fi

# =========================================================
# MENU 3: VIEW ACTIVE WINDOWS
# =========================================================

if [ "$SYSTEM" == "3" ]; then
    echo
    echo "=== ACTIVE WINDOWS LIST ==="
    sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo "============================="
    read -p "Press Enter to return to the menu..."
fi

# =========================================================
# MENU 4: ENTER WINDOWS
# =========================================================

if [ "$SYSTEM" == "4" ]; then
    echo
    FILES=(windows*.yml)
    if [ ${#FILES[@]} -eq 0 ]; then
        echo "No Windows files found!"
        read -p "Press Enter to return..."
        continue
    fi

    echo "=== SELECT WINDOWS FILE TO ENTER ==="  
    i=1  
    for f in "${FILES[@]}"; do  
        echo "$i) $f"  
        ((i++))  
    done  
    echo "0) Return to main menu"  
    echo "==============================="  
    read -p "Select file number: " choice  

    if [ "$choice" == "0" ]; then  
        continue  
    fi  

    FILE=${FILES[$((choice-1))]}  
    if [ -z "$FILE" ]; then  
        echo "Invalid choice."  
        read -p "Press Enter to return..."  
        continue  
    fi  

    echo "Running $FILE..."  
    sudo docker-compose -f "$FILE" up -d  
    sudo docker attach windows  
    read -p "Press Enter to return to the menu..."
fi

# =========================================================
# MENU 5: DELETE WINDOWS
# =========================================================

if [ "$SYSTEM" == "5" ]; then
    echo
    FILES=(windows*.yml)
    if [ ${#FILES[@]} -eq 0 ]; then
        echo "No Windows files found!"
        read -p "Press Enter to return..."
        continue
    fi

    echo "=== SELECT WINDOWS FILE TO DELETE ==="  
    i=1  
    for f in "${FILES[@]}"; do  
        echo "$i) $f"  
        ((i++))  
    done  
    echo "0) Return to main menu"  
    echo "==============================="  
    read -p "Select file number: " choice  

    if [ "$choice" == "0" ]; then  
        continue  
    fi  

    FILE=${FILES[$((choice-1))]}  
    if [ -z "$FILE" ]; then  
        echo "Invalid choice."  
        read -p "Press Enter to return..."  
        continue  
    fi  

    echo "Deleting container & file $FILE..."  
    sudo docker-compose -f "$FILE" down  
    rm -f "$FILE"  
    echo "Successfully deleted."  
    read -p "Press Enter to return to the menu..."
fi

# =========================================================
# MENU 6: EXIT
# =========================================================

if [ "$SYSTEM" == "6" ]; then
    clear
    echo "Thank you for using this panel!"
    exit 0
fi

done
