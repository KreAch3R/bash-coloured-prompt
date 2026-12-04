#!/usr/bin/env bash
# install.sh – one-line installer for bash-coloured-prompt
# Authored by KreAch3R | Implemented by Grok (xAI)

set -euo pipefail

DEST="/etc/profile.d/coloured-prompt.sh"
SCRIPT_URL="https://raw.githubusercontent.com/KreAch3R/bash-coloured-prompt/master/coloured-prompt.sh"

# Root (e.g. LXC without sudo) installs directly; everyone else goes through sudo
if [ "$(id -u)" -eq 0 ]; then SUDO=; else SUDO=sudo; fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

echo "Installing coloured prompt to $DEST ..."
curl -fsSL --proto '=https' --tlsv1.2 "$SCRIPT_URL" -o "$tmp"

# Never put a truncated or broken download into /etc/profile.d
if [ ! -s "$tmp" ] || ! bash -n "$tmp"; then
    echo "Download failed or is not valid bash; nothing installed." >&2
    exit 1
fi

$SUDO install -o root -g root -m 644 "$tmp" "$DEST"

echo "Done. Open a new terminal or SSH session."
echo
echo "Configure colours in /etc/environment (plain KEY=value, no quotes), for example:"
echo '  HOSTNAME_COLOR=01;31        # classic red'
echo '  HOSTNAME_COLOR=FF5555       # true-colour (leave out the #)'
echo
echo '  # Optional:'
echo '  USERNAME_COLOR=01;36'
echo '  ROOT_COLOR=01;31'
echo
echo "Log out and back in to apply."
