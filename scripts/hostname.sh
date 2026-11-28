#!/usr/bin/env bash
set -euo pipefail

# Make sure the script is run with sudo privileges
[[ $EUID -eq 0 ]] || { echo "This script must be run with sudo."; exit 1; }

NAME="${1:-}"
if [[ -z $NAME ]]; then
  read -rp "Hostname [$(hostname)]: " NAME </dev/tty
  NAME="${NAME:-$(hostname)}"
fi
NAME="${NAME,,}"

# Only letters, digits and hyphens; must not start or end with a hyphen
if [[ ! $NAME =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]]; then
  echo "Invalid hostname: use only a-z, 0-9 and '-', not at the start or end."
  exit 1
fi
 
if [[ $NAME == "$(hostname)" ]]; then
  echo "Hostname is already $NAME."
  exit 0
fi
 
hostnamectl set-hostname "$NAME"

# Keep '/etc/hosts' in sync, otherwise sudo complains about resolving the host
if grep -qE '^127\.0\.1\.1[[:space:]]' /etc/hosts; then
  sed -i -E "s/^127\.0\.1\.1[[:space:]].*/127.0.1.1 $NAME/" /etc/hosts
else
  echo "127.0.1.1 $NAME" >> /etc/hosts
fi
 
echo "Hostname set to $NAME."