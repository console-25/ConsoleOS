#!/bin/bash

echo "======================================"
echo "   PANEL V26 - AUTO SETUP SCRIPT"
echo "======================================"
echo ""

# ── 1. Download Zip File ──────────────────
echo "[1/5] Downloading panel.zip..."

ZIP_URL="https://github.com/manz4vps/Panel-By-Manz4Vps/raw/refs/heads/main/panel.zip"

curl -L -o panel.zip "$ZIP_URL"
if [ $? -ne 0 ]; then
  echo "ERROR: Failed to download panel.zip!"
  exit 1
fi
echo "OK panel.zip downloaded successfully."
echo ""

# ── 2. Extract Zip File ───────────────────
echo "[2/5] Extracting files to workspace..."

unzip -o panel.zip
if [ $? -ne 0 ]; then
  echo "ERROR: Failed to extract panel.zip! Make sure the zip file is not corrupted."
  exit 1
fi

rm panel.zip

# Verify: Check whether required files exist after extraction
for FILE in index.js package.json; do
  if [ -f "$FILE" ]; then
    echo "  OK $FILE is available."
  else
    echo "ERROR: File $FILE was not found after extraction! Make sure the files are not inside a subfolder when creating panel.zip."
    exit 1
  fi
done

echo "OK Files successfully extracted and ready."
echo ""

# ── 3. Install Node.js + npm packages ─────
echo "[3/5] Installing npm packages..."

if ! command -v npm &> /dev/null; then
  echo "  npm not found, downloading Node.js binary directly..."
  NODE_VERSION="20.18.0"
  NODE_TAR="/tmp/node-v${NODE_VERSION}-linux-x64.tar.xz"
  NODE_DIR="/tmp/node-v${NODE_VERSION}-linux-x64"

  curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" -o "$NODE_TAR"
  if [ $? -ne 0 ]; then
    echo "ERROR: Failed to download Node.js binary!"
    exit 1
  fi

  tar -xf "$NODE_TAR" -C /tmp/
  if [ $? -ne 0 ]; then
    echo "ERROR: Failed to extract Node.js!"
    exit 1
  fi

  export PATH="$NODE_DIR/bin:$PATH"

  if ! command -v npm &> /dev/null; then
    echo "ERROR: npm still not found after installation!"
    exit 1
  fi
  echo "  Node.js $(node -v) successfully installed."
fi

npm install
if [ $? -ne 0 ]; then
  echo "  npm install failed, trying with --legacy-peer-deps..."
  npm install --legacy-peer-deps
  if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install npm packages!"
    exit 1
  fi
fi
echo "OK NPM packages successfully installed."
echo ""

# ── 4. Setup replit.nix & .replit ─────────
echo "[4/5] Writing Replit configuration..."

if cat > replit.nix << 'EOF'
{pkgs}: {
  deps = [
    pkgs.xorg.libX11
    pkgs.xorg.libXext
    pkgs.xorg.libXrender
    pkgs.xorg.libXtst
    pkgs.xorg.libXi
  ];
}
EOF
then
  echo "  OK replit.nix successfully written."
else
  echo "  SKIP replit.nix (blocked by Replit, no problem)."
fi

if cat > .replit << 'EOF'
modules = ["nodejs-20"]

[nix]
channel = "stable-25_05"

[workflows]
runButton = "Project"

[[workflows.workflow]]
name = "Project"
mode = "parallel"
author = "agent"

[[workflows.workflow.tasks]]
task = "workflow.run"
args = "Start application"

[[workflows.workflow]]
name = "Start application"
author = "agent"

[[workflows.workflow.tasks]]
task = "shell.exec"
args = "node index.js"
waitForPort = 5000

[workflows.workflow.metadata]
outputType = "webview"

[[ports]]
localPort = 5000
externalPort = 80
EOF
then
  echo "  OK .replit successfully written."
else
  echo "  SKIP .replit (blocked by Replit, workflow has already been configured automatically)."
fi

echo "OK Configuration step completed."
echo ""

echo "======================================"
echo "   SETUP COMPLETE!"
echo "======================================"
echo ""
echo "Panel V26 is ready to run."
echo "Press the Run button in Replit to start."
echo ""