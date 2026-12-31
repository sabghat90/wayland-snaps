#!/usr/bin/env bash
set -euo pipefail

# Scaffold a new Wayland-native Electron Snap app using whatsapp-wayland as template
# and pre-filling Snapcraft metadata defaults from snapcraft-defaults.md.
#
# Usage:
#   ./new-wayland-snap.sh <snap-name> "<App Title>" "<https://app-url>" ["<Service Description>"]

SNAP_NAME="${1:?Usage: $0 <snap-name> \"<App Title>\" \"<https://app-url>\" [\"<Service>\"]}"
APP_TITLE="${2:?Missing App Title}"
APP_URL="${3:?Missing App URL}"
SERVICE_DESC="${4:-$APP_TITLE}"

HUB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$HUB_DIR/whatsapp-wayland"
DEST_DIR="$HUB_DIR/$SNAP_NAME"

if [ -e "$DEST_DIR" ]; then
  echo "Error: $DEST_DIR already exists." >&2
  exit 1
fi

HOST="$(python3 -c "from urllib.parse import urlparse; print(urlparse('$APP_URL').hostname or '')")"
SHORT_NAME="${SNAP_NAME%-wayland}"

echo "==> Copying template to $DEST_DIR"
mkdir -p "$DEST_DIR"
tar -C "$TEMPLATE_DIR" \
  --exclude='.git' \
  --exclude='node_modules' \
  --exclude='*.snap' \
  --exclude='parts' \
  --exclude='stage' \
  --exclude='prime' \
  --exclude='assets/screenshot.png' \
  --exclude='assets/banner.png' \
  -cf - . | tar -C "$DEST_DIR" -xf -

# Rename desktop file
if [ -f "$DEST_DIR/snap/gui/whatsapp-wayland.desktop" ]; then
  mv "$DEST_DIR/snap/gui/whatsapp-wayland.desktop" "$DEST_DIR/snap/gui/${SNAP_NAME}.desktop"
  sed -i "s/whatsapp-wayland/$SNAP_NAME/g; s/WhatsApp Wayland/$APP_TITLE/g" "$DEST_DIR/snap/gui/${SNAP_NAME}.desktop"
fi

# Update package.json
sed -i "s/whatsapp-wayland/$SNAP_NAME/g; s/WhatsApp Wayland/$APP_TITLE/g" "$DEST_DIR/package.json"

# Update snap/snapcraft.yaml with saved defaults
cat > "$DEST_DIR/snap/snapcraft.yaml" <<EOF
name: $SNAP_NAME
title: $APP_TITLE
base: core24
version: "1.0.0"
summary: Lightweight Wayland desktop client for $SERVICE_DESC
icon: snap/gui/icon.png
source-code: https://github.com/sabghat90/${SNAP_NAME}-linux
issues: https://github.com/sabghat90/${SNAP_NAME}-linux/issues
website: https://github.com/sabghat90/${SNAP_NAME}-linux
description: |
  A minimal, unofficial Electron wrapper giving $SERVICE_DESC
  one clean Linux Wayland window with always-on-top pin, persistent login,
  zoom controls, and GNOME-style right-side window buttons.

  Install:
    sudo snap install $SNAP_NAME

  Update:
    sudo snap refresh $SNAP_NAME

  Keyboard shortcuts:
    Ctrl+= / Ctrl+- / Ctrl+0  Zoom in / out / reset
    Ctrl+R                    Reload
    Ctrl+Q                    Quit completely

grade: stable
confinement: strict
license: MIT

platforms:
  amd64:

apps:
  $SNAP_NAME:
    command: bin/snap-launch.sh
    extensions: [gnome]
    desktop: usr/share/applications/${SNAP_NAME}.desktop
    environment:
      ELECTRON_FORCE_IS_PACKAGED: "true"
      TMPDIR: \$XDG_RUNTIME_DIR
    plugs: [network, network-bind, audio-playback, audio-record, camera, screen-inhibit-control, desktop, desktop-legacy, opengl, home, removable-media, unity7, wayland, x11, browser-support]

parts:
  app:
    plugin: dump
    source: .
    source-type: local
    build-packages:
      - curl
      - unzip
    override-build: |
      craftctl default
      if [ ! -x "\$CRAFT_PART_INSTALL/node_modules/electron/dist/electron" ]; then
        mkdir -p "\$CRAFT_PART_INSTALL/node_modules/electron/dist"
        curl -fL "https://github.com/electron/electron/releases/download/v37.10.3/electron-v37.10.3-linux-x64.zip" -o /tmp/electron.zip
        unzip -q -o /tmp/electron.zip -d "\$CRAFT_PART_INSTALL/node_modules/electron/dist"
        printf 'electron' > "\$CRAFT_PART_INSTALL/node_modules/electron/path.txt"
        chmod +x "\$CRAFT_PART_INSTALL/node_modules/electron/dist/electron"
        rm -f /tmp/electron.zip
      fi
      # Trim unused Electron locales and docs to reduce Snap Store download size
      find "\$CRAFT_PART_INSTALL/node_modules/electron/dist/locales" -type f ! -name 'en-US.pak' -delete 2>/dev/null || true
      rm -f "\$CRAFT_PART_INSTALL/node_modules/electron/dist/LICENSES.chromium.html"
    stage-packages: [libasound2t64, libatk1.0-0t64, libatk-bridge2.0-0t64, libcups2t64, libdrm2, libgbm1, libgtk-3-0t64, libnotify4, libnspr4, libnss3, libpango-1.0-0, libsecret-1-0, libx11-xcb1, libxcomposite1, libxdamage1, libxfixes3, libxkbcommon0, libxrandr2, libxss1, libxtst6]
    organize:
      snap/gui/${SNAP_NAME}.desktop: usr/share/applications/${SNAP_NAME}.desktop
      snap/gui/icon.png: usr/share/icons/hicolor/256x256/apps/${SNAP_NAME}.png
      snap/local/snap-launch.sh: bin/snap-launch.sh
    prime: [main.js, package.json, titlebar.html, titlebar-preload.js, assets/**, node_modules/electron/dist/**, bin/snap-launch.sh, usr/**, lib/**, -node_modules/electron/dist/chrome-sandbox]
EOF

# Update README.md with Snap Store badges
cat > "$DEST_DIR/README.md" <<EOF
# $SNAP_NAME

> A lightweight, unofficial **$SERVICE_DESC** desktop client for Linux built for **native Wayland** with zero DOM injection.

![Platform](https://img.shields.io/badge/platform-Linux%20(Wayland%20%7C%20X11)-informational)
![Electron](https://img.shields.io/badge/electron-37-47848F)
![Snap](https://img.shields.io/badge/snap-core24%20%7C%20strict-82BEA0)
![License](https://img.shields.io/badge/license-MIT-blue)

[![Get it from the Snap Store](https://snapcraft.io/en/light/install.svg)](https://snapcraft.io/$SNAP_NAME)

[![$SNAP_NAME](https://snapcraft.io/$SNAP_NAME/badge.svg)](https://snapcraft.io/$SNAP_NAME)
[![$SNAP_NAME](https://snapcraft.io/$SNAP_NAME/trending.svg?name=0)](https://snapcraft.io/$SNAP_NAME)

## Installation

\`\`\`bash
sudo snap install $SNAP_NAME
\`\`\`

## Build & Publish

\`\`\`bash
~/wayland-snaps/build-in-warm-lxd.sh .
snapcraft register $SNAP_NAME
snapcraft upload --release=stable ~/wayland-snaps/builds/${SNAP_NAME}_1.0.0_amd64.snap
\`\`\`

## License

MIT
EOF

# Reuse cached Electron binary if available
ZIP="\$(ls ~/.cache/electron/*/electron-v37.10.3-linux-x64.zip 2>/dev/null | head -n 1 || true)"
if [ -n "\$ZIP" ]; then
  mkdir -p "\$DEST_DIR/node_modules/electron/dist"
  unzip -q -o "\$ZIP" -d "\$DEST_DIR/node_modules/electron/dist"
  printf 'electron' > "\$DEST_DIR/node_modules/electron/path.txt"
  chmod +x "\$DEST_DIR/node_modules/electron/dist/electron"
fi

echo "==> Scaffolded $DEST_DIR"
echo "    Next: update URL/hosts in main.js (target: $APP_URL, host: $HOST), partition: persist:$SHORT_NAME, and icon in assets/icon.png + snap/gui/icon.png"
EOF
