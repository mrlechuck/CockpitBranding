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

# --remove-destination: Cockpit ships logo.png/favicon.ico as symlinks into
# /usr/share/pixmaps; without this, cp would write *through* the symlink and
# clobber the shared pixmap. This replaces the symlink with our real file.
cp -f --remove-destination "$SRC"/branding/* "$TARGET/"

# One cache-busting token per install, reused below. branding.css references
# url("logo.png") without a version, so a new avatar would otherwise stay cached;
# stamp it here (and the branding.css link in login.html further down).
TS="$(date +%s)"
awk -v ts="$TS" '{ gsub(/logo\.png(\?v=[0-9]+)?/, "logo.png?v=" ts); print }' \
    "$TARGET/branding.css" > "$TARGET/branding.css.tmp" && mv "$TARGET/branding.css.tmp" "$TARGET/branding.css"

# --- PWA: make an installed home-screen app use the myCockpit icon and a dark
# status bar. branding.css (CSS only) can't add <meta>/<link> tags, so we inject
# them into Cockpit's login page. Idempotent, backed up, restorable by
# uninstall.sh. Only lines before </head> are added — nothing existing changes.
# (Re-run this after a Cockpit upgrade, which rewrites login.html.)
LOGIN="/usr/share/cockpit/static/login.html"
if [ -f "$LOGIN" ]; then
    echo "Adding PWA tags to $LOGIN (home-screen icon + dark status bar) …"
    [ -f "$LOGIN.mycockpit-orig" ] || cp "$LOGIN" "$LOGIN.mycockpit-orig"
    BLOCK="$(mktemp)"
    cat > "$BLOCK" <<'HTML'
  <!-- mycockpit-pwa-begin -->
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta name="mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent" />
  <meta name="apple-mobile-web-app-title" content="myCockpit" />
  <meta name="theme-color" content="#0b1020" />
  <link rel="apple-touch-icon" href="/cockpit/static/apple-touch-icon.png" />
  <link rel="apple-touch-icon-precomposed" href="/cockpit/static/apple-touch-icon.png" />
  <link rel="icon" type="image/png" href="/cockpit/static/mycockpit-192.png" />
  <link rel="manifest" href="/cockpit/static/mycockpit.webmanifest" />
  <script>
    // Turn the "by mrlechuck" credit into a GitHub link: branding.css draws
    // the static text via #brand::after; .credit-linked hides it and this
    // real anchor (styled by #mycockpit-credit) takes its place.
    document.addEventListener("DOMContentLoaded", function () {
        var b = document.getElementById("brand");
        if (!b || document.getElementById("mycockpit-credit")) return;
        b.classList.add("credit-linked");
        var a = document.createElement("a");
        a.id = "mycockpit-credit";
        a.href = "https://github.com/mrlechuck";
        a.target = "_blank";
        a.rel = "noopener";
        a.textContent = "by mrlechuck";
        b.appendChild(a);
    });
  </script>
  <!-- mycockpit-pwa-end -->
HTML
    # Drop any previously injected block (idempotent), then insert a fresh one
    # right before </head>. awk (not sed) keeps this portable across sed flavors.
    awk '/<!-- mycockpit-pwa-begin -->/ { skip = 1 }
         skip == 0 { print }
         /<!-- mycockpit-pwa-end -->/ { skip = 0 }' "$LOGIN" > "$LOGIN.stripped"
    awk 'FNR==NR { blk = blk $0 ORS; next }
         /<\/head>/ && !done { printf "%s", blk; done = 1 }
         { print }' "$BLOCK" "$LOGIN.stripped" > "$LOGIN.tmp" && mv "$LOGIN.tmp" "$LOGIN"
    rm -f "$BLOCK" "$LOGIN.stripped"

    # Cache-bust the branding.css link in login.html with the same token, so a
    # re-install actually reloads the new styles (the page has no version query).
    awk -v ts="$TS" '{ gsub(/cockpit\/static\/branding\.css(\?v=[0-9]+)?/, "cockpit/static/branding.css?v=" ts); print }' "$LOGIN" > "$LOGIN.tmp" && mv "$LOGIN.tmp" "$LOGIN"
else
    echo "Note: $LOGIN not found — skipping PWA tags (home-screen icon/status bar)."
fi

echo
echo "Done. Reload Cockpit in the browser with a hard refresh (Ctrl+Shift+R)."
echo "Branding directory in use depends on /etc/os-release ID = '$OS_ID'."
echo "PWA: on the phone, remove and re-add the app to the home screen so the new"
echo "icon and dark status bar are picked up (iOS caches them at add time)."
