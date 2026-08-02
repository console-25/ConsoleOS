#!/bin/bash
set -euo pipefail
clear

# Colors
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
CYAN="\e[36m"
RESET="\e[0m"
BOLD="\e[1m"

# --- DELETE FUNCTION (Data Logic Outside the Folder) ---
hapus_container() {
    local container_name=$1
    local file_script="$container_name.sh"
    
    # Determine the data folder location in the parent directory (cd ..)
    local parent_dir
    parent_dir="$(cd .. && pwd)"
    local data_dir="$parent_dir/vmdata_$container_name"

    echo -e "${YELLOW}➤ Processing deletion: $container_name${RESET}"

    # 1. Stop & Delete Docker Container
    if docker ps -a --format '{{.Names}}' | grep -q "^${container_name}$"; then
        docker rm -f "$container_name" >/dev/null 2>&1
        echo -e "   - Docker Container: ${GREEN}Deleted${RESET}"
    else
        echo -e "   - Docker Container: ${RED}Not found${RESET}"
    fi

    # 2. Delete Script File (.sh) -> This is in the current folder
    if [ -f "$file_script" ]; then
        rm "$file_script"
        echo -e "   - Script File ($file_script): ${GREEN}Deleted${RESET}"
    else
        echo -e "   - Script File: ${RED}Not found${RESET}"
    fi

    # 3. Delete Data Folder -> This is in the parent directory (outside)
    if [ -d "$data_dir" ]; then
        rm -rf "$data_dir"
        echo -e "   - Data Folder ($data_dir): ${GREEN}Deleted${RESET}"
    else
        echo -e "   - Data Folder (outside): ${RED}Not found${RESET}"
    fi

    # Note: We don't need to delete .bashrc here because the Menu 6 logic is now universal.
    echo ""
}

# Banner
cat << "EOF"
 ██████╗ ██████╗ ███╗   ██╗███████╗ ██████╗ ██╗     ███████╗
██╔════╝██╔═══██╗████╗  ██║██╔════╝██╔═══██╗██║     ██╔════╝
██║     ██║   ██║██╔██╗ ██║███████╗██║   ██║██║     █████╗  
██║     ██║   ██║██║╚██╗██║╚════██║██║   ██║██║     ██╔══╝  
╚██████╗╚██████╔╝██║ ╚████║███████║╚██████╔╝███████╗███████╗
 ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝╚══════╝
EOF
sleep 0.7
clear

echo -e "\033[1;32m✨ Made by Console\033[0m"
sleep 0.6
echo -e "\033[1;34m🐳 Docker Credit to Console\033[0m"
sleep 0.5
clear

# Main menu
while true; do
  echo -e "${BOLD}${CYAN}🚀 === VPS OS MENU ===${RESET}"
  echo -e "${YELLOW}1)${RESET} 🧱 Create New VPS OS"
  echo -e "${YELLOW}2)${RESET} 🔍 View Active Containers"
  echo -e "${YELLOW}3)${RESET} ⏹️ Stop Container"
  echo -e "${YELLOW}4)${RESET} 🗑️ Delete Container"
  echo -e "${YELLOW}5)${RESET} 💻 Run VPS Manually"
  echo -e "${YELLOW}6)${RESET} 🔄 Install Auto Start"
  echo -e "${YELLOW}0)${RESET} ❌ Exit"
  echo
  read -rp "Choose an option (0-6): " MENU

  case "$MENU" in
    1)
      clear
      echo -e "${BOLD}${CYAN}🧰 Choose OS:${RESET}"
      echo -e "1) Debian 11"
      echo -e "2) Debian 12"
      echo -e "3) Ubuntu 22"
      echo -e "4) Ubuntu 24"
      echo -e "0) Back"
      read -rp "Choose: " OS

      case "$OS" in
        1) IMAGE="manz4vps/debian11"; NAME="debian11" ;;
        2) IMAGE="manz4vps/debian12"; NAME="debian12" ;;
        3) IMAGE="manz4vps/ubuntu22"; NAME="ubuntu22" ;;
        4) IMAGE="manz4vps/ubuntu24"; NAME="ubuntu24" ;;
        5) continue ;;
        *) echo "Invalid"; sleep 1; continue ;;
      esac

      read -rp "RAM (example: 5G): " RAM
      read -rp "CPU (example: 2): " CPU
      read -rp "Disk (example: 20G): " DISK

      # --- DATA LOCATION IN PARENT DIRECTORY ---
      PARENT_DIR="$(cd .. && pwd)"
      HOST_DATA_DIR="$PARENT_DIR/vmdata_$NAME"
      
      echo -e "${YELLOW}Creating data folder at: $HOST_DATA_DIR${RESET}"
      mkdir -p "$HOST_DATA_DIR"
      
      FILE="$NAME.sh"

      cat > "$FILE" <<EOF
#!/bin/bash
docker run -it --rm \\
  --name "$NAME" \\
  --device /dev/kvm \\
  -v "$HOST_DATA_DIR":/vmdata \\
  -e RAM="$RAM" \\
  -e CPU="$CPU" \\
  -e DISK_SIZE="$DISK" \\
  "$IMAGE"
EOF

      chmod +x "$FILE"
      bash "$FILE"
      ;;

    2)
      clear
      docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
      read -rp "Enter..." ;;

    3)
      clear
      docker ps --format "table {{.Names}}\t{{.Status}}"
      read -rp "Container name: " C
      docker stop "$C"
      ;;

    4)
      clear
      echo -e "${BOLD}${RED}🗑️  DELETE CONTAINER & DATA${RESET}"
      
      files=(*.sh)
      if [ ! -e "${files[0]}" ]; then
          echo -e "${RED}No script files (.sh) found in this folder!${RESET}"
          read -rp "Enter to return..."
          continue
      fi

      echo "Available Containers:"
      i=1
      for file in "${files[@]}"; do
          echo -e "${YELLOW}$i)${RESET} $file"
          ((i++))
      done
      
      echo -e "${RED}88) 💥 DELETE ALL${RESET}"
      echo -e "${CYAN}0)  🔙 Back${RESET}"
      
      echo ""
      read -rp "Choose Number: " DEL_OPT
      
      if [ "$DEL_OPT" -eq 0 ]; then
          continue
      elif [ "$DEL_OPT" -eq 88 ]; then
          echo -e "\n${BOLD}${RED}⚠️  STRONG WARNING! ⚠️${RESET}"
          echo -e "You are about to delete ${BOLD}ALL${RESET} containers and data."
          read -rp "Are you sure? (y/n): " SURE
          if [[ "$SURE" == "y" || "$SURE" == "Y" ]]; then
              for file in "${files[@]}"; do
                  C_NAME=$(basename "$file" .sh)
                  hapus_container "$C_NAME"
              done
              echo -e "${BOLD}Done! Everything has been cleaned up.${RESET}"
          else
              echo "Cancelled."
          fi
      elif [[ "$DEL_OPT" =~ ^[0-9]+$ ]] && [ "$DEL_OPT" -ge 1 ] && [ "$DEL_OPT" -le "${#files[@]}" ]; then
          TARGET_FILE="${files[$((DEL_OPT-1))]}"
          C_NAME=$(basename "$TARGET_FILE" .sh)
          
          read -rp "Delete $C_NAME along with its data? (y/n): " SURE
          if [[ "$SURE" == "y" || "$SURE" == "Y" ]]; then
              hapus_container "$C_NAME"
              echo -e "${BOLD}Deletion completed.${RESET}"
          else
              echo "Cancelled."
          fi
      else
          echo -e "${RED}Invalid option!${RESET}"
      fi
      read -rp "Enter to return..."
      ;;

    5)
      clear
      ls *.sh 2>/dev/null || echo "No files found"
      read -rp "File name: " F
      bash "$F"
      ;;

    6)
      clear
      echo -e "${BOLD}${CYAN}🔄 VPS Auto Start Setup (Universal)${RESET}"
      
      # Check whether this universal setting already exists in bashrc
      if grep -q "VPS AUTO START SETTINGS" ~/.bashrc; then
          echo -e "${YELLOW}Auto start is already installed.${RESET}"
          echo "This script is already automatic/universal. No need to install it again even if you switch OS."
      else
          # Get the current script folder location
          CURRENT_DIR=$(pwd)
          
          # Inject Universal Logic into .bashrc
          # This script will search for any .sh file in this folder when logging in
          cat <<EOF >> ~/.bashrc

# === VPS AUTO START SETTINGS ===
# Script manager location variable (Automatic)
VPS_MANAGER_DIR="$CURRENT_DIR"

# Find the first .sh file found in that folder (Universal)
TARGET_FILE=\$(ls "\$VPS_MANAGER_DIR"/*.sh 2>/dev/null | head -n 1)

if [ -f "\$TARGET_FILE" ]; then
    CONTAINER_NAME=\$(basename "\$TARGET_FILE" .sh)

    # Check whether the container is already running
    if docker ps --format '{{.Names}}' | grep -q "^\${CONTAINER_NAME}\$"; then
        echo -e "\033[1;33m⚠️  Container \${CONTAINER_NAME} is already running!\033[0m"
        read -rp "Stop the container and enter again? (y/n): " YN
        if [[ "\$YN" == "y" || "\$YN" == "Y" ]]; then
            echo -e "\033[1;31m⏹️  Stopping container...\033[0m"
            docker stop \${CONTAINER_NAME}
            echo -e "\033[1;32m🚀 Restarting...\033[0m"
            bash "\$TARGET_FILE"
        else
            echo "Okay, staying in the host terminal."
        fi
    else
        # If the container is stopped, start it directly without asking
        bash "\$TARGET_FILE"
    fi
fi
# =================================
EOF
          echo -e "${GREEN}Success!${RESET} Universal Auto Start has been installed."
          echo -e "Now .bashrc will automatically detect the .sh script you have."
      fi
      read -rp "Enter to return..." 
      ;;

    0)
      clear
      echo -e "${GREEN}Exiting...${RESET}"
      exit 0
      ;;
      
    *)
      echo -e "${RED}Invalid option!${RESET}"
      sleep 1
      ;;
  esac
  clear
done