#!/usr/bin/env bash
# Remote control of the Hyprland session over VNC from the home LAN
set -euo pipefail
source "$(dirname "$(dirname "${BASH_SOURCE[0]}")")/.config"

section "wayvnc"

HOME_LAN="${HOME_LAN:-10.0.0.0/24}"
WAYVNC_DIR="${HOME}/.config/wayvnc"

apt_install wayvnc

# Copied, not linked: use_relative_paths resolves rsa_key.pem next to the real file
copy_config wayvnc/config "${WAYVNC_DIR}/config"
[[ -f "${WAYVNC_DIR}/rsa_key.pem" ]] || ssh-keygen -m pem -t rsa -N '' -q -f "${WAYVNC_DIR}/rsa_key.pem"
chmod 600 "${WAYVNC_DIR}/rsa_key.pem"

sudo ufw allow from "${HOME_LAN}" to any port 5900 proto tcp comment wayvnc

log "wayvnc installed: starts with Hyprland; connect to $(hostname):5900 with your login password"
