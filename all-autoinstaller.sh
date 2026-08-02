#!/bin/bash

# === COLOR CONFIGURATION ===
MERAH="\033[31m"
HIJAU="\033[32m"
KUNING="\033[33m"
BIRU="\033[36m"
UNGU="\033[35m"
CYAN="\033[1;36m"
PUTIH="\033[37m"
RESET="\033[0m"
TEBAL="\033[1m"

# Trap CTRL+C
trap 'echo -e "\n${MERAH}Exiting...${RESET}"; exit 0' SIGINT

# Banner Console
banner() {
    clear
    echo -e "${CYAN}================================================================${RESET}"
    echo -e "${UNGU}   ██████╗ ██████╗ ███╗   ██╗███████╗ ██████╗ ██╗     ███████╗  ${RESET}"
    echo -e "${UNGU}  ██╔════╝██╔═══██╗████╗  ██║██╔════╝██╔═══██╗██║     ██╔════╝  ${RESET}"
    echo -e "${UNGU}  ██║     ██║   ██║██╔██╗ ██║███████╗██║   ██║██║     █████╗    ${RESET}"
    echo -e "${UNGU}  ██║     ██║   ██║██║╚██╗██║╚════██║██║   ██║██║     ██╔══╝    ${RESET}"
    echo -e "${UNGU}  ╚██████╗╚██████╔╝██║ ╚████║███████║╚██████╔╝███████╗███████╗  ${RESET}"
    echo -e "${UNGU}   ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝╚══════╝  ${RESET}"
    echo -e "${CYAN}================================================================${RESET}"
    echo -e "${PUTIH}              CONSOLE OS INSTALLER | BY CONSOLE                ${RESET}"
    echo -e "${CYAN}================================================================${RESET}"
}

# Check curl
cek_curl() {
    if ! command -v curl &>/dev/null; then
        echo -ne "${KUNING}⚙️ Installing curl...${RESET}"
        if [ -f /etc/debian_version ]; then
            apt-get update -qq && apt-get install -y curl -qq > /dev/null 2>&1
        elif [ -f /etc/redhat-release ]; then
            yum install -y curl > /dev/null 2>&1
        fi
        echo -e " ${HIJAU}[OK]${RESET}"
    fi
}

# Run function
jalankan() {
    local url=$1
    cek_curl
    echo -e "\n${HIJAU}🚀 Running script...${RESET}"
    sleep 1

    # Check whether the link is alive/dead
    if curl --output /dev/null --silent --head --fail "$url"; then
        bash <(curl -fsSL "$url")
    else
        echo -e "${MERAH}❌ Failed: Script link is dead/not found!${RESET}"
        echo -e "${KUNING}URL: $url${RESET}"
    fi

    echo -e "\n${CYAN}---------------------------------------------${RESET}"
    # Use -r so pressing Enter does not cause problems
    read -n 1 -s -r -p "Press any key to return..."
}

# === WINGS SUB-MENU (NEW) ===
menu_wings() {
    local sub_opt
    while true; do
        clear
        echo -e "${CYAN}=============================================${RESET}"
        echo -e "${KUNING}         🪶  WINGS INSTALLER MENU          ${RESET}"
        echo -e "${CYAN}=============================================${RESET}"
        echo -e " ${TEBAL}1)${RESET}🦇 Pterodactyl Wings (Original)"
        echo -e " ${TEBAL}2)${RESET}🕊️ Feather Wings (FeatherPanel)"
        echo -e "${CYAN}---------------------------------------------${RESET}"
        echo -e " ${TEBAL}0)${RESET}🔙 Back to Main Menu"
        echo -e "${CYAN}=============================================${RESET}"

        echo -ne "${TEBAL}Choose [0-2]: ${RESET}"
        read -r sub_opt
        sub_opt=$(echo "$sub_opt" | tr -d '[:space:]')

        case $sub_opt in
            1) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/wings.sh" ;;
            2) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/FeatherWings.sh" ;;
            0) return ;;
            "")
                ;;
            *) echo -e "${MERAH}Invalid choice.${RESET}"; sleep 1 ;;
        esac
    done
}

# === CONNECTION SUB-MENU ===
menu_connection() {
    local sub_opt
    while true; do
        clear
        echo -e "${CYAN}=============================================${RESET}"
        echo -e "${KUNING}        🌐 CONNECTION & TUNNEL MENU        ${RESET}"
        echo -e "${CYAN}=============================================${RESET}"
        echo -e " ${TEBAL}1)${RESET}⚒️ Install LocalToNet"
        echo -e " ${TEBAL}2)${RESET}🔨 Install Tailscale"
        echo -e " ${TEBAL}3)${RESET}🔨 Tailscale (Public IP)"
        echo -e " ${TEBAL}4)${RESET}⚒️ Install MineCube (Minecraft IP)"
        echo -e " ${TEBAL}5)${RESET}🛠️ Install Playit.gg"
        echo -e " ${TEBAL}6)${RESET}🖥️ Playit Run 24/7"
        echo -e "${CYAN}---------------------------------------------${RESET}"
        echo -e " ${TEBAL}0)${RESET}🔙 Back to Main Menu"
        echo -e "${CYAN}=============================================${RESET}"

        echo -ne "${TEBAL}Choose [0-6]: ${RESET}"
        read -r sub_opt

        # Clean input from spaces/leftover Enter
        sub_opt=$(echo "$sub_opt" | tr -d '[:space:]')

        case $sub_opt in
            1) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/install-localtonet.sh" ;;
            2) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/install-tailscale.sh" ;;
            3) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/tailscale-port.sh" ;;
            4) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/minekub-ip.sh" ;;
            5) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/playitInstaller.sh" ;;
            6) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scrip/playit24-7" ;;
            0) return ;;
            "")
                ;;
            *) echo -e "${MERAH}Invalid choice.${RESET}"; sleep 1 ;;
        esac
    done
}

# === CLOUDFLARE SUB-MENU ===
menu_cloudflare() {
    local sub_opt
    while true; do
        clear
        echo -e "${CYAN}=============================================${RESET}"
        echo -e "${KUNING}            ☁️  CLOUDFLARE MENU            ${RESET}"
        echo -e "${CYAN}=============================================${RESET}"
        echo -e " ${TEBAL}1)${RESET}☁️ Cloudflare Raw Script (Manual)"
        echo -e " ${TEBAL}2)${RESET}🔒 Cloudflared Tunnel (Token)"
        echo -e "${CYAN}---------------------------------------------${RESET}"
        echo -e " ${TEBAL}0)${RESET}🔙 Back to Main Menu"
        echo -e "${CYAN}=============================================${RESET}"

        echo -ne "${TEBAL}Choose [0-2]: ${RESET}"
        read -r sub_opt

        # Clean input from spaces/leftover Enter
        sub_opt=$(echo "$sub_opt" | tr -d '[:space:]')

        case $sub_opt in
            1) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/cloudflare.sh" ;;
            2) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/token-cloudflare.sh" ;;
            0) return ;;
            "")
                ;;
            *) echo -e "${MERAH}Invalid choice.${RESET}"; sleep 1 ;;
        esac
    done
}

# === MAIN MENU ===
while true; do
    banner
    echo -e " ${TEBAL}1)${RESET} Pterodactyl Panel"
    echo -e " ${TEBAL}2)${RESET} Install Wings (Ptero/Feather) ▶"
    echo -e " ${TEBAL}3)${RESET} SSH (Connect)"
    echo -e " ${TEBAL}4)${RESET} Connection Tools (Playit/MineCube) ▶"
    echo -e " ${TEBAL}5)${RESET} Blueprint Framework"
    echo -e " ${TEBAL}6)${RESET} Install Cloudflare ▶"
    echo -e " ${TEBAL}7)${RESET} Install Theme"
    echo -e " ${TEBAL}8)${RESET} Install Addon"
    echo -e " ${TEBAL}9)${RESET} Install SSHX (Remote)"
    echo -e " ${TEBAL}10)${RESET} Install CtrlPanel (Billing)"
    echo -e " ${TEBAL}11)${RESET} Install Code-Server"

    echo -e "${CYAN}---------------------------------------------${RESET}"
    echo -e " ${TEBAL}0)${RESET}🚪 EXIT"
    echo -e "${CYAN}=============================================${RESET}"

    echo -ne "${TEBAL}Enter choice [0-9]: ${RESET}"
    read -r pilihan

    pilihan=$(echo "$pilihan" | tr -d '[:space:]')

    case $pilihan in
        1) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/panel.sh" ;;
        2) menu_wings ;;
        3) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/ssh.sh" ;;
        4) menu_connection ;;
        5) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/blueprint.sh" ;;
        6) menu_cloudflare ;;
        7) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/theme.sh" ;;
        8) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/addon.sh" ;;
        9) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/sshx.sh" ;;
        10) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/CtrlPanel.sh" ;;
        11) jalankan "https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/Scripts/code-server.sh" ;;
        0)
            echo -e "\n${HIJAU}Thank you for using this script!${RESET}"
            exit 0
            ;;
        "")
            # If empty (just pressed Enter), do nothing and don't show an error
            ;;
        *)
            echo -e "${MERAH}[!] Invalid choice.${RESET}"
            sleep 1
            ;;
    esac
done