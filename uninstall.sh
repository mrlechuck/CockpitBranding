#!/bin/bash
# Remove the custom Cockpit branding installed by install.sh.
# Restores the original branding.css if one was backed up.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo ./uninstall.sh" >&2; exit 1; }

OS_ID=default
if [ -r /etc/os-release ]; then
    . /etc/os-release
    OS_ID="${ID:-default}"
fi
TARGET="/usr/share/cockpit/branding/$OS_ID"

SRC="$(cd "$(dirname "$0")" && pwd)"

# Remove the files we installed (by name, so we don't touch unrelated ones)
for f in "$SRC"/branding/*; do
    rm -f "$TARGET/$(basename "$f")"
done

# Restore a backed-up branding.css if present
if [ -f "$TARGET/branding.css.orig" ]; then
    mv "$TARGET/branding.css.orig" "$TARGET/branding.css"
    echo "Restored original branding.css"
fi

echo "Branding removed from $TARGET. Hard-refresh Cockpit (Ctrl+Shift+R)."
