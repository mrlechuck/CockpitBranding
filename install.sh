#!/bin/bash
# Install the custom Cockpit branding.
# Run as root on the Linux server: sudo ./install.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo ./install.sh" >&2; exit 1; }
[ -d /usr/share/cockpit ] || { echo "Cockpit not installed (/usr/share/cockpit missing)" >&2; exit 1; }

SRC="$(cd "$(dirname "$0")" && pwd)"

# Cockpit picks the branding directory from /etc/os-release ID (falling back to
# "default"). Install into the OS-specific dir so our branding.css is loaded.
OS_ID=default
if [ -r /etc/os-release ]; then
    . /etc/os-release
    OS_ID="${ID:-default}"
fi
TARGET="/usr/share/cockpit/branding/$OS_ID"

echo "Installing branding into $TARGET …"
mkdir -p "$TARGET"

# Back up an existing branding.css once, so uninstall can restore it
if [ -f "$TARGET/branding.css" ] && [ ! -f "$TARGET/branding.css.orig" ]; then
    cp "$TARGET/branding.css" "$TARGET/branding.css.orig"
    echo "Backed up existing branding.css → branding.css.orig"
fi

cp -f "$SRC"/branding/* "$TARGET/"

echo
echo "Done. Reload Cockpit in the browser with a hard refresh (Ctrl+Shift+R)."
echo "Branding directory in use depends on /etc/os-release ID = '$OS_ID'."
