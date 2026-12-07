#!/usr/bin/env bash
set -euo pipefail

# Set up the variables
REPO="visualsofpaul/home"
RAW="https://raw.githubusercontent.com/$REPO/main"
DEST="/opt/home"
SUFFIX="fritz.box"

# Make sure the script is run with sudo privileges
[[ $EUID -eq 0 ]] || { echo "This script must be run with sudo."; exit 1; }

# Install Docker and Docker Compose if not already installed
curl -fsSL "$RAW/scripts/bootstrap.sh" | bash

# Download compose.yml and stacks
mkdir -p "$DEST" && cd "$DEST"
curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/main" \
  | tar -xz --strip-components=1 --wildcards '*/compose.yml' '*/stacks/*'

# Set hostname and create .env if it doesn't exist
if [[ ! -e .env ]]; then
  read -rp "Hostname [$(hostname)]: " NAME </dev/tty
  curl -fsSL "$RAW/scripts/hostname.sh" | bash -s -- "${NAME:-$(hostname)}"
  HOST="$(hostname)"

  read -rp "Data directory [/srv/data]: " DATA_DIR </dev/tty
  cat > .env <<ENV
DOMAIN=$HOST.$SUFFIX
DATA_DIR=${DATA_DIR:-/srv/data}
TZ=$(timedatectl show -p Timezone --value 2>/dev/null || echo Europe/Berlin)
ENV
  chmod 600 .env
fi

# Read the values without executing the file
DOMAIN="$(grep -m1 '^DOMAIN=' .env | cut -d= -f2-)"
DATA_DIR="$(grep -m1 '^DATA_DIR=' .env | cut -d= -f2-)"

mkdir -p "$DATA_DIR/forgejo"
chown 1000:1000 "$DATA_DIR/forgejo"
mkdir -p /srv/data/vaultwarden
chown 1000:1000 /srv/data/vaultwarden

# Create the Docker network and start the containers
docker network create proxy 2>/dev/null || true
docker compose up -d

echo "Done. Open https://$DOMAIN"