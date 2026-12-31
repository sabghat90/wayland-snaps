#!/usr/bin/env bash
set -euo pipefail

# Reusable Snap builder that reuses an already-warm core24 + gnome LXD container
# so you do NOT re-download gtk-common-themes, gnome-46-2404, mesa-2404, or gnome-46-2404-sdk.
#
# Usage:
#   ./build-in-warm-lxd.sh /path/to/app-dir [warm-container-name]

APP_DIR="$(realpath "${1:?Usage: $0 <app-dir> [warm-container-name]}")"
WARM_CONTAINER="${2:-snapcraft-teams-wayland-amd64-4370911}"
OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/builds" && pwd)"
APP_NAME="$(basename "$APP_DIR")"

echo "==> Packing $APP_NAME using warm LXD container: $WARM_CONTAINER"
lxc --project snapcraft start "$WARM_CONTAINER" >/dev/null 2>&1 || true

# Copy project into a fresh folder inside the container (avoids interfering with /root/project)
REMOTE_DIR="/root/builds/$APP_NAME"
lxc --project snapcraft exec "$WARM_CONTAINER" -- bash -c "rm -rf '$REMOTE_DIR' && mkdir -p '$REMOTE_DIR'"
tar -C "$APP_DIR" \
  --exclude='.git' \
  --exclude='*.snap' \
  --exclude='parts' \
  --exclude='stage' \
  --exclude='prime' \
  -cf - . | lxc --project snapcraft exec "$WARM_CONTAINER" -- tar -C "$REMOTE_DIR" -xf -

# Build inside the warm container in destructive-mode (snaps are already installed there!)
lxc --project snapcraft exec "$WARM_CONTAINER" -- bash -c "cd '$REMOTE_DIR' && snapcraft pack --destructive-mode --verbosity=brief"

# Pull the resulting .snap file back to ~/wayland-snaps/builds/
SNAP_FILE="$(lxc --project snapcraft exec "$WARM_CONTAINER" -- bash -c "ls -1 '$REMOTE_DIR'/*.snap | head -n 1" | tr -d '\r')"
SNAP_BASE="$(basename "$SNAP_FILE")"
mkdir -p "$OUT_DIR"
lxc --project snapcraft file pull "$WARM_CONTAINER$SNAP_FILE" "$OUT_DIR/$SNAP_BASE"
echo "==> Saved: $OUT_DIR/$SNAP_BASE"
