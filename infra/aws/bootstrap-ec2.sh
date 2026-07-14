#!/usr/bin/env bash
# =============================================================================
# bootstrap-ec2.sh
# Bootstraps an AWS EC2 Ubuntu 22.04 instance for Chrome extension
# development and headless Chromium testing.
#
# Usage:
#   chmod +x bootstrap-ec2.sh
#   sudo ./bootstrap-ec2.sh
# =============================================================================

set -euo pipefail

LOG_FILE="/var/log/bootstrap-ec2.log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting EC2 bootstrap..."

# ── 1. System Update ──────────────────────────────────────────────────────────
echo "[INFO] Updating system packages..."
apt-get update -y && apt-get upgrade -y

# ── 2. Core Dependencies ──────────────────────────────────────────────────────
echo "[INFO] Installing core dependencies..."
apt-get install -y \
    curl \
    git \
    unzip \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    build-essential

# ── 3. Node.js (via NodeSource) ───────────────────────────────────────────────
echo "[INFO] Installing Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs
echo "[INFO] Node version: $(node -v) | NPM version: $(npm -v)"

# ── 4. Chromium (Headless) ────────────────────────────────────────────────────
echo "[INFO] Installing Chromium for headless testing..."
apt-get install -y chromium-browser

CHROMIUM_VERSION=$(chromium-browser --version 2>/dev/null || echo "not found")
echo "[INFO] Chromium: $CHROMIUM_VERSION"

# ── 5. Project Clone ──────────────────────────────────────────────────────────
# Replace with your actual repo URL before running
REPO_URL="https://github.com/YOUR_USERNAME/YOUR_REPO.git"
PROJECT_DIR="/home/ubuntu/ai-content-blocker"

if [ ! -d "$PROJECT_DIR" ]; then
    echo "[INFO] Cloning project repository..."
    git clone "$REPO_URL" "$PROJECT_DIR"
    chown -R ubuntu:ubuntu "$PROJECT_DIR"
else
    echo "[INFO] Repository already exists, pulling latest..."
    cd "$PROJECT_DIR" && git pull
fi

# ── 6. Firewall (UFW) ─────────────────────────────────────────────────────────
echo "[INFO] Configuring UFW firewall..."
ufw allow OpenSSH
ufw --force enable

# ── 7. Done ───────────────────────────────────────────────────────────────────
echo "[$(date '+%Y-%m-%d %H:%M:%S')] EC2 bootstrap complete."
echo "[INFO] Log saved to: $LOG_FILE"
