#!/usr/bin/env bash
# =============================================================================
# bootstrap-azure.sh
# Bootstraps a Microsoft Azure Ubuntu 22.04 VM (Standard_B1s) for parallel
# development testing and cross-region validation.
#
# Usage:
#   chmod +x bootstrap-azure.sh
#   sudo ./bootstrap-azure.sh
# =============================================================================

set -euo pipefail

LOG_FILE="/var/log/bootstrap-azure.log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Azure VM bootstrap..."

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
    build-essential \
    jq

# ── 3. Azure CLI ──────────────────────────────────────────────────────────────
echo "[INFO] Installing Azure CLI..."
curl -sL https://aka.ms/InstallAzureCLIDeb | bash
echo "[INFO] Azure CLI version: $(az --version | head -1)"

# ── 4. Node.js (via NodeSource) ───────────────────────────────────────────────
echo "[INFO] Installing Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs
echo "[INFO] Node version: $(node -v) | NPM version: $(npm -v)"

# ── 5. Chromium (Headless) ────────────────────────────────────────────────────
echo "[INFO] Installing Chromium for headless testing..."
apt-get install -y chromium-browser

CHROMIUM_VERSION=$(chromium-browser --version 2>/dev/null || echo "not found")
echo "[INFO] Chromium: $CHROMIUM_VERSION"

# ── 6. Project Clone ──────────────────────────────────────────────────────────
# Replace with your actual repo URL before running
REPO_URL="https://github.com/YOUR_USERNAME/YOUR_REPO.git"
PROJECT_DIR="/home/azureuser/ai-content-blocker"

if [ ! -d "$PROJECT_DIR" ]; then
    echo "[INFO] Cloning project repository..."
    git clone "$REPO_URL" "$PROJECT_DIR"
    chown -R azureuser:azureuser "$PROJECT_DIR"
else
    echo "[INFO] Repository already exists, pulling latest..."
    cd "$PROJECT_DIR" && git pull
fi

# ── 7. Done ───────────────────────────────────────────────────────────────────
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Azure VM bootstrap complete."
echo "[INFO] Log saved to: $LOG_FILE"
