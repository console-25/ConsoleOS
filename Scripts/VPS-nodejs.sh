const { spawn, execSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const readline = require('readline');

console.clear();
console.log("\x1b[36m╔══════════════════════════════════════════════════════════════════════════╗\x1b[0m");
console.log("\x1b[36m║ \x1b[35m\x1b[1m 🚀 PTERO-VM: V42 (UNIVERSAL COMPATIBILITY) 🚀                        \x1b[0m\x1b[36m ║\x1b[0m");
console.log("\x1b[36m║ \x1b[32m ✨ Smart Unzip (Python Fallback) • Anti-Bom • Clean Menu ✨          \x1b[0m\x1b[36m ║\x1b[0m");
console.log("\x1b[36m╚══════════════════════════════════════════════════════════════════════════╝\x1b[0m\n");

const cpuArch = os.arch(); 
let archName = 'x86_64';
if (cpuArch === 'arm64' || cpuArch === 'aarch64' || cpuArch === 'arm') archName = 'aarch64';

const LINK_PROOT = `https://github.com/ysdragon/proot-static/releases/download/v5.4.0/proot-${archName}-static`;

function cleanExternalSystem() {
    console.log("\x1b[33m[PROCESS] Removing old OS (index.js is safe)...\x1b[0m");
    try { 
        execSync("find . -mindepth 1 -maxdepth 1 ! -name 'index.js' ! -name 'node_modules' -exec rm -rf {} +", { stdio: 'ignore' }); 
    } catch (e) {}
}

function assembleYsdragon() {
    console.log(`\x1b[34m[DOWNLOAD]\x1b[0m Downloading Ysdragon Proot v5.4.0 (${archName})...`);
    try { execSync(`curl -L -s -o proot "${LINK_PROOT}"`); } catch(e){}

    console.log("\x1b[34m[DOWNLOAD]\x1b[0m Downloading Original Ysdragon Files...");
    try {
        execSync('curl -L -A "Mozilla/5.0" -s -o ysdragon.zip "https://github.com/ysdragon/Pterodactyl-VPS-Egg/archive/refs/heads/main.zip"');
        
        console.log("\x1b[33m[EXTRACT]\x1b[0m Extracting files (Using Smart Unzip)...");
        
        // 🌟 MAIN V42 FEATURE: SMART EXTRACTOR (PYTHON BACKUP)
        try {
            // Try the normal method (unzip)
            execSync('unzip -o -q ysdragon.zip');
        } catch (e) {
            console.log("\x1b[31m[INFO] 'unzip' was not found! Trying the Python method...\x1b[0m");
            try {
                // If that fails, use Python
                execSync('python3 -m zipfile -e ysdragon.zip .');
            } catch (e2) {
                try {
                    // Try the older Python command
                    execSync('python -m zipfile -e ysdragon.zip .');
                } catch (e3) {
                    // Try bsdtar (usually available in minimal images)
                    try { 
                        execSync('bsdtar -xf ysdragon.zip'); 
                    } catch(e4) {
                        console.log("\x1b[31m[FATAL] This server is really missing everything! Neither unzip nor Python is available.\x1b[0m");
                        process.exit(1);
                    }
                }
            }
        }
        
        console.log("\x1b[33m[PROCESS] Organizing file system...\x1b[0m");
        execSync('cp -r Pterodactyl-VPS-Egg-main/scripts/* ./ 2>/dev/null || true');
        execSync('cp Pterodactyl-VPS-Egg-main/scripts/vnc/install.sh ./vnc_install.sh 2>/dev/null || true');
        execSync('rm -rf Pterodactyl-VPS-Egg-main ysdragon.zip scripts');

        console.log("\x1b[35m[PATCHING]\x1b[0m Applying Anti-Bom & Error-Fix patches...");
        
        let ep = fs.readFileSync('entrypoint.sh', 'utf8');
        ep = ep.replace(/\/usr\/local\/bin\/proot/g, '/home/container/proot');
        ep = ep.replace(/"\/install\.sh"/g, '"/home/container/install.sh"');
        ep = ep.replace(/sh \/helper\.sh/g, 'sh /home/container/helper.sh');
        ep = ep.replace(/MODIFIED_STARTUP=.*/g, 'MODIFIED_STARTUP="bash"'); 
        fs.writeFileSync('entrypoint.sh', ep);

        let hp = fs.readFileSync('helper.sh', 'utf8');
        hp = hp.replace(/\/usr\/local\/bin\/proot/g, '/home/container/proot');
        hp = hp.replace(/cp \/common\.sh/g, 'cp /home/container/common.sh');
        hp = hp.replace(/cp \/run\.sh/g, 'cp /home/container/run.sh');
        fs.writeFileSync('helper.sh', hp);

        // Anti-Bom Reinstall Ysdragon (SAFE!)
        let runSh = fs.readFileSync('run.sh', 'utf8');
        runSh = runSh.replace(/find \/ -mindepth 1 -xdev -delete.*/g, 'find / -mindepth 1 -maxdepth 1 ! -name "index.js" ! -name "node_modules" -exec rm -rf {} + > /dev/null 2>&1');
        fs.writeFileSync('run.sh', runSh);

        let inst = fs.readFileSync('install.sh', 'utf8');
        inst = inst.replace(/\. \/common\.sh/g, '. /home/container/common.sh');
        inst = inst.replace(/cp \/common\.sh \/run\.sh/g, 'cp /home/container/common.sh /home/container/run.sh');
        inst = inst.replace(/\[ -f "\/vnc_install\.sh" \]/g, '[ -f "/home/container/vnc_install.sh" ]');
        inst = inst.replace(/cp \/vnc_install\.sh/g, 'cp /home/container/vnc_install.sh');
        inst = inst.replace("echo \"$response\" | jq -e '.error' >/dev/null 2>&1", "echo \"$response\" | grep -q '\"error\"' >/dev/null 2>&1");
        inst = inst.replace("echo \"$response\" | jq -r '.label'", "echo \"$response\" | grep -o '\"label\":\"[^\"]*' | cut -d'\"' -f4");

        const aptBypass = `
    mkdir -p "$ROOTFS_DIR/etc/apt/apt.conf.d" 2>/dev/null || true
    echo 'APT::Get::AllowUnauthenticated "true";' > "$ROOTFS_DIR/etc/apt/apt.conf.d/99-pterovm" 2>/dev/null || true
    echo 'Acquire::AllowInsecureRepositories "true";' >> "$ROOTFS_DIR/etc/apt/apt.conf.d/99-pterovm" 2>/dev/null || true
    echo 'APT::Sandbox::User "root";' >> "$ROOTFS_DIR/etc/apt/apt.conf.d/99-pterovm" 2>/dev/null || true
    sed -i 's/^deb /deb [trusted=yes] /g' "$ROOTFS_DIR/etc/apt/sources.list" 2>/dev/null || true
    rm -rf "$ROOTFS_DIR/etc/apt/trusted.gpg.d/"* 2>/dev/null || true
        `;
        inst = inst.replace(/mkdir -p "\$ROOTFS_DIR\/home\/container\/"/g, aptBypass + '\n    mkdir -p "$ROOTFS_DIR/home/container/"');
        fs.writeFileSync('install.sh', inst);

        console.log("\x1b[32m[SUCCESS] Ysdragon system is ready!\x1b[0m");
    } catch (e) {
        console.log("\x1b[31m[ERROR] Failed to assemble. Check the logs above.\x1b[0m"); 
        process.exit(1);
    }
}

function grantFullPermissions() {
    try {
        const files = fs.readdirSync('./');
        for (const f of files) {
            if (f.endsWith('.sh') || f === 'proot') fs.chmodSync(f, 0o777); 
        }
    } catch (e) {}
}

function runYsdragon() {
    grantFullPermissions();
    const envPalsu = Object.assign({}, process.env, { STARTUP: "bash", HOME: "/home/container" });
    const child = spawn('bash', ['/home/container/entrypoint.sh'], { stdio: 'inherit', env: envPalsu });
    child.on('exit', (c) => console.log(`\n\x1b[33m[INFO] Server stopped. Please click Restart in the Panel.\x1b[0m`));
}

// === MAIN CONTROL MENU ===
const rl = readline.createInterface({ input: process.stdin, output: process.stdout });

if (fs.existsSync('./entrypoint.sh') && fs.existsSync('./proot')) {
    console.log("\x1b[32m[SYSTEM] Ysdragon OS is already installed!\x1b[0m");
    rl.question("\x1b[33mType 'enter' (Enter) to launch the OS, or 'reset' to remove the OS externally:\x1b[0m\n\x1b[36m> \x1b[0m", (ans) => {
        rl.close();
        if (ans.toLowerCase().trim() === 'reset') {
            cleanExternalSystem();
            console.log("\x1b[32m[SUCCESS] Old OS has been removed! (index.js SAFE). Please click Restart in the panel.\x1b[0m");
            process.exit(0);
        } else {
            console.log("\x1b[32mLaunching OS...\x1b[0m");
            runYsdragon();
        }
    });
} else {
    // DIRECTLY LAUNCH YSDRAGON, NO MORE NODE.JS MENU!
    console.log("\x1b[33m[INFO] System is not installed. Preparing the original Ysdragon installation...\x1b[0m");
    assembleYsdragon();
    runYsdragon();
}