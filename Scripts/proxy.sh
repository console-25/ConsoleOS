true /*
# ====================================================
# [ PART 1: BASH SCRIPT FOR VPS ]
# (Node.js will treat this section as a comment)
# ====================================================

FRP_VERSION="0.54.0"
CONFIG_FILE="/etc/frp/frpc.ini"
SERVICE_FILE="/etc/systemd/system/frpc.service"

echo "====================================================="
echo "      🚀 FRP TUNNEL SETUP (MODE: VPS BASH) 🚀        "
echo "====================================================="

# Spinner Animation
spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\'
    while [ "$(ps a | awk '{print $1}' | grep $pid 2>/dev/null)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "      \b\b\b\b\b\b"
}

if [ -f "$CONFIG_FILE" ]; then
    PTERO_IP=$(grep -m 1 '^server_addr' $CONFIG_FILE | awk '{print $3}')
    TUNNEL_PORT=$(grep -m 1 '^server_port' $CONFIG_FILE | awk '{print $3}')
    MC_PORT=$(grep -m 1 '^local_port' $CONFIG_FILE | awk '{print $3}')

    echo "[ INFO ] FRP TUNNEL IS ALREADY INSTALLED!"
    echo "Current configuration:"
    echo "- Pterodactyl IP : $PTERO_IP"
    echo "- Tunnel Port    : $TUNNEL_PORT"
    echo "- MC Join Port   : $MC_PORT"
    echo "====================================================="
    
    read -p "Do you want to change the configuration? (y/n): " confirm
    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        read -p "Enter new Pterodactyl IP : " PTERO_IP
        read -p "Enter new Tunnel Port    : " TUNNEL_PORT
        read -p "Enter new MC Join Port   : " MC_PORT
        
        cat <<CONFIG | sudo tee $CONFIG_FILE > /dev/null
[common]
server_addr = ${PTERO_IP}
server_port = ${TUNNEL_PORT}

[minecraft_java_tcp]
type = tcp
local_ip = 127.0.0.1
local_port = ${MC_PORT}
remote_port = ${MC_PORT}

[minecraft_bedrock_udp]
type = udp
local_ip = 127.0.0.1
local_port = ${MC_PORT}
remote_port = ${MC_PORT}
CONFIG
        sudo systemctl restart frpc
        echo "[ SUCCESS ] SETTINGS UPDATED SUCCESSFULLY!"
    else
        echo "[ SUCCESS ] Continuing without changes."
    fi
    exit 0
fi

# NEW VPS SETUP
read -p "[ INPUT ] Enter Pterodactyl Panel IP : " PTERO_IP
read -p "[ INPUT ] Enter Main Tunnel Port    : " TUNNEL_PORT
read -p "[ INPUT ] Enter MC Join Port         : " MC_PORT
echo ""

ARCH=$(uname -m)
case "$ARCH" in
    x86_64) FRP_ARCH="amd64" ;;
    aarch64|arm64) FRP_ARCH="arm64" ;;
    armv7l|armv6l|armv8l) FRP_ARCH="arm" ;;
    i386|i686) FRP_ARCH="386" ;;
    mips64) FRP_ARCH="mips64" ;;
    *) FRP_ARCH="amd64" ;;
esac

echo -n "[ INFO ] Downloading FRP Client (${FRP_ARCH})..."
wget -q https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/frp_${FRP_VERSION}_linux_${FRP_ARCH}.tar.gz &
spinner $!
echo " Done."

echo -n "[ INFO ] Extracting files..."
tar -zxf frp_${FRP_VERSION}_linux_${FRP_ARCH}.tar.gz &
spinner $!
sudo mkdir -p /etc/frp
sudo mv frp_${FRP_VERSION}_linux_${FRP_ARCH}/frpc /usr/local/bin/frpc
sudo chmod +x /usr/local/bin/frpc
echo " Done."

echo -n "[ INFO ] Cleaning up..."
rm -rf frp_${FRP_VERSION}_linux_${FRP_ARCH}.tar.gz frp_${FRP_VERSION}_linux_${FRP_ARCH} &
spinner $!
echo " Done."

echo -n "[ INFO ] Creating configuration..."
cat <<CONFIG | sudo tee $CONFIG_FILE > /dev/null
[common]
server_addr = ${PTERO_IP}
server_port = ${TUNNEL_PORT}

[minecraft_java_tcp]
type = tcp
local_ip = 127.0.0.1
local_port = ${MC_PORT}
remote_port = ${MC_PORT}

[minecraft_bedrock_udp]
type = udp
local_ip = 127.0.0.1
local_port = ${MC_PORT}
remote_port = ${MC_PORT}
CONFIG
echo " Done."

echo -n "[ INFO ] Creating Systemd Service..."
cat <<SVC | sudo tee $SERVICE_FILE > /dev/null
[Unit]
Description=FRP Client Auto-Start
After=network.target network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/bin/frpc -c /etc/frp/frpc.ini
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
SVC
sudo systemctl daemon-reload
sudo systemctl enable frpc > /dev/null 2>&1
sudo systemctl restart frpc
echo " Done."

echo "====================================================="
echo "[ SUCCESS ] ALL-IN-ONE VPS SETUP COMPLETE!"
echo "Tunnel is running permanently in the background."
echo "====================================================="

# Important so the VPS does not read the Node.js code below
exit 0
*/

// ====================================================
// [ PART 2: NODE.JS SCRIPT FOR PTERODACTYL ]
// (The Bash terminal will never reach this section)
// ====================================================

const { execSync, spawn } = require('child_process');
const fs = require('fs');
const os = require('os');

const FRP_VERSION = "0.54.0";
const cpuArch = os.arch();
let frpArch = "amd64"; 

if (cpuArch === 'x64') frpArch = 'amd64';
else if (cpuArch === 'arm64' || cpuArch === 'aarch64') frpArch = 'arm64';
else if (cpuArch === 'arm') frpArch = 'arm';
else if (cpuArch === 'ia32') frpArch = '386';
else if (cpuArch === 'mips64') frpArch = 'mips64';
else if (cpuArch === 'mips64el') frpArch = 'mips64le';
else frpArch = cpuArch; 

const FILE_NAME = `frp_${FRP_VERSION}_linux_${frpArch}.tar.gz`;
const DIR_NAME = `frp_${FRP_VERSION}_linux_${frpArch}`;
const CONFIG_FILE = 'frps.ini';

console.log("=====================================================");
console.log("    🚀 FRP SERVER SETUP (MODE: PTERODACTYL) 🚀       ");
console.log(`[ INFO ] CPU: ${cpuArch} -> FRP Version: ${frpArch}`);
console.log("=====================================================");

function simpanConfig(port) {
    const iniContent = `[common]\nbind_port = ${port}\n`;
    fs.writeFileSync(CONFIG_FILE, iniContent);
    console.log(`[ SUCCESS ] Configuration saved (Port: ${port}).`);
}

function lanjutkanSetup(port) {
    console.log("\n[ INFO ] Starting FRP process...");
    if (!fs.existsSync('./frps')) {
        console.log(`[ INFO ] Downloading FRP Server (${frpArch})...`);
        try {
            execSync(`curl -sL https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/${FILE_NAME} -o ${FILE_NAME}`);
            console.log("[ INFO ] Extracting files...");
            execSync(`tar -zxf ${FILE_NAME}`);
            execSync(`mv ${DIR_NAME}/frps ./frps`);
            console.log("[ INFO ] Cleaning up temporary files...");
            execSync(`rm -rf ${FILE_NAME} ${DIR_NAME}`);
        } catch (err) {
            console.log("[ ERROR ] Failed to download/extract FRP. Check your internet connection.");
            process.exit(1);
        }
    }
    
    execSync('chmod +x ./frps');
    console.log(`[ RUN ] Starting tunnel on port ${port}...`);
    const frps = spawn('./frps', ['-c', `./${CONFIG_FILE}`]);

    frps.stdout.on('data', (data) => process.stdout.write(`[ FRP ] ${data}`));
    frps.stderr.on('data', (data) => process.stderr.write(`[ ERR ] ${data}`));

    setInterval(() => {}, 1000 * 60 * 60);
}

process.stdin.setEncoding('utf-8');
let isFirstRun = !fs.existsSync(CONFIG_FILE);
let step = isFirstRun ? 'ASK_PORT' : 'ASK_CHANGE';
let savedPort = null;

if (isFirstRun) {
    console.log("[ WARNING ] THIS IS THE FIRST TIME RUNNING THE SCRIPT");
    console.log("[ PROMPT ] Enter Main Tunnel Port:");
} else {
    try {
        const configContent = fs.readFileSync(CONFIG_FILE, 'utf-8');
        const match = configContent.match(/bind_port\s*=\s*(\d+)/);
        savedPort = match ? match[1] : null;
    } catch (e) { savedPort = null; }
    
    console.log(`[ INFO ] Current Tunnel Port: ${savedPort}`);
    console.log("[ PROMPT ] Change tunnel port? (y/n): ");
}

process.stdin.on('data', (data) => {
    let input = data.trim();
    if (step === 'DONE') return;

    if (step === 'ASK_PORT') {
        if (input && !isNaN(input)) {
            console.log(`\n[ SUCCESS ] Port set to: ${input}`);
            simpanConfig(input);
            step = 'DONE';
            lanjutkanSetup(input);
        } else {
            console.log("\n[ ERROR ] Port must be a number!");
            console.log("[ PROMPT ] Enter Tunnel Port:");
        }
    } else if (step === 'ASK_CHANGE') {
        if (input.toLowerCase() === 'y') {
            console.log("\n[ PROMPT ] Enter new Tunnel Port:");
            step = 'ASK_NEW_PORT';
        } else {
            console.log("\n[ SUCCESS ] Using existing port.");
            step = 'DONE';
            lanjutkanSetup(savedPort);
        }
    } else if (step === 'ASK_NEW_PORT') {
         if (input && !isNaN(input)) {
            console.log(`\n[ SUCCESS ] Port changed to: ${input}`);
            simpanConfig(input);
            step = 'DONE';
            lanjutkanSetup(input);
        } else {
            console.log("\n[ ERROR ] Port must be a number!");
            console.log("[ PROMPT ] Enter new Tunnel Port:");
        }
    }
});