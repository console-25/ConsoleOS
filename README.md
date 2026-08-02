<div align="center">

# 🐳 ConsoleOS | VPS MANAGEMENT TOOLKIT
### The Ultimate VPS Automation & OS Manager
**By console-25**

[![GitHub stars](https://img.shields.io/github/stars/manz4vps/DockerOS?style=for-the-badge&color=yellow)](https://github.com/console-25/ConsoleOS/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/manz4vps/DockerOS?style=for-the-badge&color=orange)](https://github.com/console-25/ConsoleOS/network)
[![GitHub issues](https://img.shields.io/github/issues/manz4vps/DockerOS?style=for-the-badge&color=red)](https://github.com/console-25/ConsoleOS/issues)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE)

<p align="center">
  <a href="#-installation">🚀 Install Now</a> •
  <a href="#-features">🔥 Features</a> •
  <a href="#-credits">🤝 Credits</a>
</p>

</div>

---

## 📖 About The Project

**ConsoleOS** is an all-in-one automation toolkit for VPS management. Designed specifically for **DevOps**, **Game Server Owners**, and VPS users who need quick setup.

Stop wasting time installing manually! This script handles:
* ✅ **VPS Installation** without a hosting panel.
* ✅ **Windows RDP Setup** on Linux VPS.
* ✅ **Auto Install Game Panel** (Pterodactyl).
* ✅ **Simple Docker Management**.

---

## 🔥 Features

| Feature | Description | Status |
| :--- | :--- | :---: |
| **🐧 OS Reinstaller** | Auto install Ubuntu 22/24, Debian 11/12 | ✅ |
| **🪟 Windows on VPS** | Install Windows Server (QEMU/KVM) | ✅ |
| **🎮 Panel Installer** | Automatically setup Game Panel & Web Panel | ✅ |
| **🐳 Docker Tools** | Build, Push, & Manage Docker Images | ✅ |

---

## 🚀 Installation

Make sure you are already logged in as **root**.

### 1️⃣ VM Repository Link
Save this link for VM setup reference:
```bash
https://github.com/console-25/vm
```

### 2️⃣ Install OS  (POPULAR 🔥)
Use this command to install the OS on your VPS (Ubuntu/Debian):
```bash
bash <(curl -s https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/vps-installer.sh)
```

### 3️⃣ Auto Install Panel
Automatic script for setting up the server management panel:
```bash
bash <(curl -s https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/all-autoinstaller.sh)
```

### 4️⃣ Install Windows
Turn your Linux VPS into Windows RDP with a single command:
```bash
bash <(curl -s https://raw.githubusercontent.com/console-25/ConsoleOS/refs/heads/main/windows-installer.sh)
```

---

## 📋 Prerequisites

* **System:** VPS / Dedicated Server
* **Virtualization:** KVM (Recommended for Windows)
* **Architecture:** `amd64` (x86_64) or `arm64`
* **Connectivity:** Stable Internet Connection

---

## 🤝 Credits

This project is developed and maintained by:

<div align="center">

### [Manz4VPS](https://github.com/console-25)

[![Github](https://img.shields.io/badge/Github-Console-black?style=flat&logo=github)](https://github.com/console-25)

</div>

Special thanks to the open-source community & Manz4vps! 🚀

---

<div align="center">
  <small><i>Note: This script is intended for educational and experimental purposes. Use it responsibly.</i></small>
</div>