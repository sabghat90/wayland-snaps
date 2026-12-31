# Complete Wayland Electron Snap Guide

End-to-end playbook for creating, packaging, documenting, releasing, and automating native Wayland Electron Snap apps in this workspace.

---

## 1. Architecture & Standard Defaults

Every app in this hub shares the same foundation:
- **Base & Extension:** `base: core24` + `extensions: [gnome]` (never set `DISABLE_WAYLAND: '1'`)
- **Confinement / Grade / License:** `strict` / `stable` / `MIT`
- **Windowing:** Electron `BaseWindow` + separate `WebContentsView`s (`titlebar.html` + target web app) — zero DOM injection
- **Screen Sharing:** `WebRTCPipeWireCapturer` + `--no-sandbox` passed before `$APP_DIR`
- **Title Bar:** GNOME-style right-side window buttons (Minimize / Maximize / Close), Always-on-top pin, Back / Forward / Reload
- **Icons:** 256×256 PNG in `assets/icon.png` and `snap/gui/icon.png`
- **GitHub Naming:** `https://github.com/sabghat90/<snap-name>-linux`
- **Snapcraft Defaults:** see [snapcraft-defaults.md](file:///home/sabghat/wayland-snaps/snapcraft-defaults.md)

---

## 2. Scaffold a New Snap

Use the generator script from this hub (automatically copies the template, reuses the cached Electron zip, fills `snap/snapcraft.yaml`, `.desktop`, `package.json`, and `README.md` with Snap Store badges):

```bash
cd ~/wayland-snaps
./new-wayland-snap.sh <snap-name> "<App Title>" "<https://app-url>" "<Service Description>"
```

Then finish customizing:
1. `main.js` — target URL(s), `ALLOWED_HOST_SUFFIXES`, `persist:<short-name>` partition, `app.setAppUserModelId`.
2. `titlebar.html` — tab names/title if using a multi-tab switcher.
3. `assets/icon.png` & `snap/gui/icon.png` — original 256×256 PNG icon.

---

## 3. Capture Screenshot (`1280×720`) & Featured Banner (`1440×480`)

- **Screenshot (`assets/screenshot.png`):** `1280×720` (16:9 PNG), composited from the app's real `titlebar.html` (1280×38) + live web view (1280×682) using an isolated temp `userData` directory so no personal chats/emails appear.
- **Featured Banner (`assets/banner.png`):** `1440×480` (3:1 PNG) matching Snapcraft's featured banner aspect ratio, with brand gradient, frosted translucent icon card, `NATIVE WAYLAND • LINUX SNAP` pill badge, title, and subtitle.

Embed the screenshot in the app's `README.md`:
```markdown
![<App Title> screenshot](assets/screenshot.png)
```

---

## 4. `snap/snapcraft.yaml` Metadata Template

Include clear install, permission, update, and shortcut commands inside `description` so the Snap Store page stays useful and auto-syncs on release:

```yaml
name: <snap-name>
title: <App Title>
base: core24
version: "1.0.0"
summary: Lightweight Wayland desktop client for <Service(s)>
icon: snap/gui/icon.png
source-code: https://github.com/sabghat90/<snap-name>-linux
issues: https://github.com/sabghat90/<snap-name>-linux/issues
website: https://github.com/sabghat90/<snap-name>-linux
description: |
  A minimal, unofficial Electron wrapper giving <Service(s)>
  one clean Linux Wayland window with always-on-top pin, persistent login,
  zoom controls, and GNOME-style right-side window buttons.

  Install:
    sudo snap install <snap-name>

  Optional permissions (if needed for calls/camera/meetings):
    sudo snap connect <snap-name>:camera
    sudo snap connect <snap-name>:audio-record
    sudo snap connect <snap-name>:screen-inhibit-control

  Update:
    sudo snap refresh <snap-name>

  Keyboard shortcuts:
    Ctrl+= / Ctrl+- / Ctrl+0  Zoom in / out / reset
    Ctrl+R                    Reload
    Ctrl+Q                    Quit completely

grade: stable
confinement: strict
license: MIT
```

---

## 5. Build Fast with Warm LXD & Publish

Reuse the warm `core24` + `gnome` LXD container so you don't re-download SDK/themes:

```bash
cd ~/wayland-snaps
./build-in-warm-lxd.sh ./<snap-name>
```

First-time Snap Store registration & publish:

```bash
snapcraft login                         # once per machine
snapcraft register <snap-name>          # once per app
snapcraft upload --release=stable ./builds/<snap-name>_1.0.0_amd64.snap
```

*(If uploading to `edge` first, promote later with `snapcraft release <snap-name> <REVISION> stable`.)*

---

## 6. GitHub Repo, Discoverability & Release

Create the repo, push code, add Snap Store homepage & topics, and tag `v1.0.0`:

```bash
cd ~/wayland-snaps/<snap-name>
git init -b main
git add .
git commit -m "Initial commit"

gh repo create sabghat90/<snap-name>-linux --public \
  --description "Lightweight Wayland desktop client for <Service(s)>" \
  --source=. --remote=origin --push

gh repo edit sabghat90/<snap-name>-linux \
  --homepage "https://snapcraft.io/<snap-name>" \
  --add-topic wayland,electron,linux,snap,snapcraft

gh release create v1.0.0 -R sabghat90/<snap-name>-linux \
  --title "<App Title> v1.0.0" \
  --notes "Install from the Snap Store: \`sudo snap install <snap-name>\` — https://snapcraft.io/<snap-name>"
```

### README Badges (add at top of `README.md`)

```markdown
[![Get it from the Snap Store](https://snapcraft.io/en/light/install.svg)](https://snapcraft.io/<snap-name>)

[![<snap-name>](https://snapcraft.io/<snap-name>/badge.svg)](https://snapcraft.io/<snap-name>)
[![<snap-name>](https://snapcraft.io/<snap-name>/trending.svg?name=0)](https://snapcraft.io/<snap-name>)
```

*(For websites/docs, the embedded Publicise iframe card is also available in `snapcraft-defaults.md`.)*

---

## 7. Snapcraft.io Web-UI Checklist (per snap)

Go to `https://snapcraft.io/<snap-name>`:

### Listing
- **Category:** select primary category (`Productivity` or `Social`)
- **Images:** upload `assets/screenshot.png` (`1280×720`)
- **Featured banner:** upload `assets/banner.png` (`1440×480`, 3:1)
- **License:** `MIT` (auto-synced from `snapcraft.yaml`)
- **Metrics:** enable **World map** and **Linux distributions**
- **Verify ownership:** **skip** for `github.com/...` URLs (you cannot add DNS TXT records to `github.com`; only custom domains you own can be verified)
- Click **Save**

### Settings
- **Visibility:** `Public`
- **Distribution:** `All territories`
- **Store:** `Global`
- **Update metadata on release:** **`Enabled`**
  > *Gotcha:* Saving manual changes on **Listing** automatically turns this **off**. Re-enable it in **Settings** afterward so future `stable` releases keep syncing descriptions/metadata from `snap/snapcraft.yaml`.

### Builds (Auto-update from GitHub)
- Click **Connect GitHub** → pick `sabghat90/<snap-name>-linux`
- Branch: `main`
- Enable automatic publish to `stable` (or `edge`)
- From then on, every push to `main` automatically rebuilds and updates Snapcraft.

---

## 8. Quick Troubleshooting

- **Corrupt / 0-byte loose git objects:** remove the empty files under `.git/objects/` and run `git fetch --all --force`.
- **Update metadata paused after web-UI edit:** re-enable under `snapcraft.io/<snap-name>/settings`.
- **Check current Snapcraft login:** `snapcraft whoami`
- **Check all snaps & revisions:** `snapcraft status <snap-name>`
