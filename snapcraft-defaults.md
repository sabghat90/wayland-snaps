# Snapcraft Store Listing Defaults

Saved from `ai-desk-wayland` (`snapcraft.io` listing page). Pre-fill these fields whenever creating a new snap in this workspace.

## Publisher / GitHub Defaults

- **GitHub Owner:** `sabghat90`
- **Primary website:** `https://github.com/sabghat90/<snap-name>-linux`
- **Source code:** `https://github.com/sabghat90/<snap-name>-linux`
- **Issues:** `https://github.com/sabghat90/<snap-name>-linux/issues`
- **Other websites:** *(none)*
- **Contacts:** *(none)*
- **Donations:** *(none)*

## `snap/snapcraft.yaml` Metadata Defaults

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

grade: stable
confinement: strict
license: MIT
```

## Snap Store Listing Settings

- **License:** `MIT` (SPDX: `MIT`)
- **Category:** *(select manually on snapcraft.io if needed)*
- **Video / Images / Featured banner:** *(optional, upload on snapcraft.io if provided)*
- **Metrics (Display public popularity charts):**
  - World map: enabled (displays where the snap is being used by country)
  - Linux distributions: enabled (displays where the snap is being used by distro)

## Reference Example (`ai-desk-wayland`)

- **Title:** AI Desk Wayland
- **Summary:** Lightweight Wayland desktop client for ChatGPT, Gemini, and Claude
- **Description:**
  > A minimal, unofficial Electron wrapper giving ChatGPT, Gemini, and Claude one clean Linux Wayland window with always-on-top pin, persistent login, zoom controls, and GNOME-style right-side window buttons.
- **Primary website / Source code:** https://github.com/sabghat90/ai-desk-wayland-linux
- **Issues:** https://github.com/sabghat90/ai-desk-wayland-linux/issues
- **Icon:** `snap/gui/icon.png`
- **License:** MIT License

## Snap Store Badges (Publicise)

Replace `<snap-name>` with the snap's store name when adding badges to a README or website.

### HTML

```html
<a href="https://snapcraft.io/<snap-name>">
  <img alt="<snap-name>" src="https://snapcraft.io/<snap-name>/badge.svg" />
</a>
<a href="https://snapcraft.io/<snap-name>">
  <img alt="<snap-name>" src="https://snapcraft.io/<snap-name>/trending.svg?name=0" />
</a>
```

### Markdown

```markdown
[![<snap-name>](https://snapcraft.io/<snap-name>/badge.svg)](https://snapcraft.io/<snap-name>)
[![<snap-name>](https://snapcraft.io/<snap-name>/trending.svg?name=0)](https://snapcraft.io/<snap-name>)
```

### Embedded Card (HTML)

Defaults: **Button:** `black` (Dark) | **Show all channels:** `true` | **Show summary:** `true` | **Show screenshot:** `true`

```html
<iframe title="Publicise card" src="https://snapcraft.io/<snap-name>/embedded?button=black&channels=true&summary=true&screenshot=true" style="width: 100%; height: 100%; border: 1px solid #CCC; border-radius: 2px;"></iframe>
```

## Snap Store Settings Defaults

- **Visibility:** `Public` (anyone can find it in the Snap Store)
- **Distribution:** `All territories`
- **Update metadata on release:** `Enabled` *(automatically syncs Listing from `snapcraft.yaml` on `stable` release; note that manual edits to the Listing page turn this off)*
- **Store:** `Global`
- **Status:** `Published`
- **Collaboration:** Manage collaborators in `dashboard.snapcraft.io`

## Runtime CPU & RAM Optimization Defaults

Always apply these defaults to new snaps in this workspace (already baked into `whatsapp-wayland`, which `new-wayland-snap.sh` uses as its template):

1. **Enable `backgroundThrottling: true`** on main `WebContentsView`s in `main.js`.
   - Lets Chromium throttle timers, animations, and rendering immediately when hidden in the tray or on an inactive tab.
   - Measured impact across all 6 running snaps: live CPU dropped from **51.3%** (open) to **2.6%** (closed to tray) — a **~95% reduction**.
   - Keep `backgroundThrottling: false` only on dedicated popped-out call/meeting windows (e.g., Teams child windows).
2. **Idle tab hibernation for multi-tab snaps** (`TAB_HIBERNATE_MS = 10 * 60 * 1000`):
   - Close inactive `WebContentsView`s after 10 minutes hidden, save their last URL in `tabLastUrls`, and reload on switch.
   - Pin notification/mail tabs in `PINNED_TABS` (`notifications`, `gmail`, `outlook`) so tray badges keep updating.
3. **Trim unused Chromium subsystems** in both `launch.sh` and `snap/local/snap-launch.sh`:
   - Add `--disable-features=HardwareMediaKeyHandling,Translate` to `ARGS`.
4. **Stop idle LXD build containers** when finished building:
   - `lxc --project snapcraft stop snapcraft-teams-wayland-amd64-4370911`
5. **Measure real RAM accurately** using cgroup v2 `memory.stat` (`anon` + `shmem`) instead of `ps` RSS (which double-counts shared Electron/Chromium pages across apps).
