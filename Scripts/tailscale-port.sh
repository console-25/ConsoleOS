#!/bin/bash
# ================================================
# TAILSCALE FUNNEL PORT MANAGER SCRIPT BY MANZ
# Automatic Numeric IP & Random Public Port
# ================================================

# --- IMPORTANT FUNCTIONS ---

# 1. Get Tailscale IPv4 address (numeric, not domain)
get_ts_ip() {
    # Use the built-in tailscale command to get the IP
    ts_ip=$(tailscale ip -4)
    if [ -z "$ts_ip" ]; then
        echo "❌ Error: Could not get Tailscale IP."
        echo "Make sure Tailscale is 'up' and connected to the internet."
        exit 1
    fi
    echo "$ts_ip"
}

# 2. Generate Random High Port (Range 20000 - 60000)
# Note: The maximum TCP port is 65535.
generate_random_port() {
    shuf -i 20000-60000 -n 1
}

# 3. Add New Port Function
add_new_port() {
    clear
    echo "=== ADD NEW PORT FORWARDING ==="
    my_ip=$(get_ts_ip)
    
    echo -n "Enter the LOCAL PORT of your server (example: 25256): "
    read local_port

    # Validate input must be a number
    if ! [[ "$local_port" =~ ^[0-9]+$ ]]; then
        echo "❌ Error: Input must be a port number!"
        read -p "Press Enter to return..."
        return
    fi

    # Generate random public port
    public_port=$(generate_random_port)

    echo ""
    echo "Processing..."
    echo "⚙️  Public Port (Random): $public_port"
    echo "🏠 Local Port (Server): $local_port"
    echo "Starting Tailscale Funnel..."

    # === THIS IS THE MAIN COMMAND ===
    # Run the funnel in the background (--bg)
    # Redirect the random public port to your selected local port
    sudo tailscale funnel --bg --tcp $public_port localhost:$local_port
    
    status_cmd=$?

    if [ $status_cmd -eq 0 ]; then
        clear
        echo "✅ SUCCESS! PORT OPENED SUCCESSFULLY."
        echo "=================================================="
        echo "GIVE THIS ADDRESS TO YOUR FRIENDS TO PLAY (Use Numeric IP):"
        echo ""
        echo "👉  $my_ip:$public_port  👈"
        echo ""
        echo "=================================================="
        echo "Note: Your local server must be running on port $local_port"
    else
        echo ""
        echo "❌ FAILED to start the funnel. Check the error log above."
    fi
    read -p "Press Enter to return to the menu..."
}

# 4. Stop Specific Port Function
stop_specific_port() {
    clear
    echo "=== STOP SPECIFIC PORT ==="
    echo "Current status:"
    # Show only lines containing 'tcp://' for a cleaner display
    tailscale funnel status | grep "tcp://"
    echo "---------------------------------"
    echo -n "Enter the PUBLIC PORT you want to stop (leading number): "
    read port_to_stop

    if ! [[ "$port_to_stop" =~ ^[0-9]+$ ]]; then
        echo "❌ Error: Input must be a number."
        read -p "Press Enter to return..."
        return
    fi

    echo "Stopping funnel on port $port_to_stop..."
    sudo tailscale funnel --tcp=$port_to_stop off
    echo "Done."
    read -p "Press Enter to return..."
}

# 5. Full Reset Function
reset_all() {
    clear
    echo "⚠️  STRONG WARNING ⚠️"
    echo "This will REMOVE ALL active port forwarding configurations."
    echo "All your friends will be disconnected."
    echo -n "Are you sure you want to RESET EVERYTHING? (type 'y' to confirm): "
    read confirm
    if [ "$confirm" == "y" ]; then
        echo "Resetting all server configuration..."
        sudo tailscale serve reset
        echo "✅ All configurations have been cleared."
    else
        echo "Cancelled."
    fi
    read -p "Press Enter to return..."
}

# --- MAIN MENU ---
while true; do
    clear
    current_ip=$(get_ts_ip)
    echo "========================================"
    echo "   🤖 TAILSCALE PORT MANAGER BY MANZ 🤖"
    echo "   Your IP: $current_ip"
    echo "========================================"
    echo "1. ➕ Add New Port (Random Public -> Local)"
    echo "2. 📜 View Active Port Status"
    echo "3. 🛑 Stop Specific Port"
    echo "4. ♻️  RESET ALL PORTS (Complete Removal)"
    echo "0. 🚪 Exit"
    echo "========================================"
    echo -n "Choose menu (1-5): "
    read choice

    case $choice in
        1) add_new_port ;;
        2) clear; tailscale funnel status; read -p "Press Enter to return..." ;;
        3) stop_specific_port ;;
        4) reset_all ;;
        0) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid choice bro."; sleep 1 ;;
    esac
done