#!/bin/bash

# Target SSH Configuration File
CONFIG_FILE="/etc/ssh/sshd_config"

echo "[*] Starting SSH configuration..."

# Step 1: Backup the original configuration (in case of errors)
if [ -f "$CONFIG_FILE" ]; then
    cp "$CONFIG_FILE" "${CONFIG_FILE}.bak"
fi

# Step 2: Force PermitRootLogin to 'yes'
# Remove the old line if present, then ensure the 'yes' setting is active
sed -i 's/^#PermitRootLogin.*/PermitRootLogin yes/' "$CONFIG_FILE"
# Check whether the line is already correct; if not, add it manually
grep -q "^PermitRootLogin yes" "$CONFIG_FILE" || echo "PermitRootLogin yes" >> "$CONFIG_FILE"

# Step 3: Force PasswordAuthentication to 'yes'
# Remove all existing PasswordAuthentication lines (commented or uncommented)
sed -i '/^#PasswordAuthentication/d' "$CONFIG_FILE"
sed -i '/^PasswordAuthentication/d' "$CONFIG_FILE"
# Add a clean new line
echo "PasswordAuthentication yes" >> "$CONFIG_FILE"

# Step 4: Restart SSH service
echo "[*] Restarting SSH service..."
# Check the service manager (systemctl or regular service)
if command -v systemctl &> /dev/null; then
    systemctl restart ssh || systemctl restart sshd
else
    service ssh restart || service sshd restart
fi

# Step 5: IMMEDIATELY Change Root Password
echo ""
echo "=================================================="
echo "   PLEASE ENTER A NEW PASSWORD FOR ROOT           "
echo "   (Type password -> Enter -> Repeat -> Enter)   "
echo "=================================================="
echo ""

# This command will immediately ask for your input
clear
echo ""
echo "======================================"
passwd root

echo ""
echo "✅ DONE! Root login is now enabled with the new password."