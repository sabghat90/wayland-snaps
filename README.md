# My Wayland Snaps Hub

Central folder linking all seven Wayland-native Electron Snap apps, their built `.snap` files (`builds/`), and reusable build instructions.

## Apps

| Folder / Symlink | Snap Store Name | GitHub Repo | Badges |
|---|---|---|---|
| [ai-desk-wayland](file:///home/sabghat/wayland-snaps/ai-desk-wayland) | `ai-desk-wayland` | [sabghat90/ai-desk-wayland-linux](https://github.com/sabghat90/ai-desk-wayland-linux) | [![ai-desk-wayland](https://snapcraft.io/ai-desk-wayland/badge.svg)](https://snapcraft.io/ai-desk-wayland) |
| [github-wayland](file:///home/sabghat/wayland-snaps/github-wayland) | `github-wayland` | [sabghat90/github-wayland-linux](https://github.com/sabghat90/github-wayland-linux) | [![github-wayland](https://snapcraft.io/github-wayland/badge.svg)](https://snapcraft.io/github-wayland) |
| [google-workspace-wayland](file:///home/sabghat/wayland-snaps/google-workspace-wayland) | `google-workspace-wayland` | [sabghat90/google-workspace-wayland-linux](https://github.com/sabghat90/google-workspace-wayland-linux) | [![google-workspace-wayland](https://snapcraft.io/google-workspace-wayland/badge.svg)](https://snapcraft.io/google-workspace-wayland) |
| [notion-wayland](file:///home/sabghat/wayland-snaps/notion-wayland) | `notion-wayland` | [sabghat90/notion-wayland-linux](https://github.com/sabghat90/notion-wayland-linux) | [![notion-wayland](https://snapcraft.io/notion-wayland/badge.svg)](https://snapcraft.io/notion-wayland) |
| [office-wayland](file:///home/sabghat/wayland-snaps/office-wayland) | `office-wayland` | [sabghat90/office-wayland-linux](https://github.com/sabghat90/office-wayland-linux) | [![office-wayland](https://snapcraft.io/office-wayland/badge.svg)](https://snapcraft.io/office-wayland) |
| [teams-wayland](file:///home/sabghat/wayland-snaps/teams-wayland) | `teams-wayland` | [sabghat90/teams-wayland-linux](https://github.com/sabghat90/teams-wayland-linux) | [![teams-wayland](https://snapcraft.io/teams-wayland/badge.svg)](https://snapcraft.io/teams-wayland) |
| [whatsapp-wayland](file:///home/sabghat/wayland-snaps/whatsapp-wayland) | `whatsapp-wayland` | [sabghat90/whatsapp-wayland-linux](https://github.com/sabghat90/whatsapp-wayland-linux) | [![whatsapp-wayland](https://snapcraft.io/whatsapp-wayland/badge.svg)](https://snapcraft.io/whatsapp-wayland) |

All built `.snap` packages are collected in `~/wayland-snaps/builds/`.

## Reusable Build Workflow (Zero Re-Downloading!)

Snapcraft normally creates one LXD container per snap name, which re-downloads `gtk-common-themes`, `gnome-46-2404`, `mesa-2404`, and `gnome-46-2404-sdk` (~25 minutes each time).

Instead, use the included helper script to pack **any** `core24` + `gnome` Electron app inside the already-warm LXD container (`snapcraft-teams-wayland-amd64-4370911`) in **~1–2 minutes**:

```bash
cd ~/wayland-snaps
./build-in-warm-lxd.sh ./whatsapp-wayland
./build-in-warm-lxd.sh ./office-wayland
```

### Upload a built `.snap` to the Snap Store

```bash
snapcraft login
snapcraft register <snap-name>      # one-time per app
snapcraft upload --release=edge ~/wayland-snaps/builds/<snap-name>_1.0.0_amd64.snap
```

### Promote `edge` → `stable`

```bash
snapcraft release <snap-name> <REVISION> stable
```

## Reusable Architecture Checklist (for creating a 4th app)

To spin up another Wayland-native Electron app from this pattern:
1. Copy `whatsapp-wayland/` to `~/my-new-app`.
2. Update `package.json`, `main.js` (URL, `ALLOWED_HOST_SUFFIXES`, `persist:<name>` partition, `app.setAppUserModelId`), `titlebar.html`, `snap/snapcraft.yaml`, and `snap/gui/<name>.desktop`.
3. Reuse the cached Electron zip without re-downloading:
   ```bash
   ZIP=$(ls ~/.cache/electron/*/electron-v37.10.3-linux-x64.zip | head -n 1)
   mkdir -p ~/my-new-app/node_modules/electron/dist
   unzip -q -o "$ZIP" -d ~/my-new-app/node_modules/electron/dist
   printf 'electron' > ~/my-new-app/node_modules/electron/path.txt
   chmod +x ~/my-new-app/node_modules/electron/dist/electron
   ```
4. Symlink it into `~/wayland-snaps/` and run `./build-in-warm-lxd.sh ./my-new-app`.
5. Keep all new apps using:
   - `base: core24` + `extensions: [gnome]` (never `DISABLE_WAYLAND: '1'`)
   - `BaseWindow` + separate `WebContentsView`s (zero DOM injection)
   - `WebRTCPipeWireCapturer` + `--no-sandbox` before `$APP_DIR`
   - Original 256×256 PNG icon in `assets/icon.png` and `snap/gui/icon.png`
