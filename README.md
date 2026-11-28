# eirik-os

My custom **Bazzite (KDE)** image: gaming, dev tools and homelab access ready from the first boot.
GitHub builds it automatically every day, so it's always up to date.

```
Image: ghcr.io/eirikhelleraknes-coder/eirik-os:latest
Base:  ghcr.io/ublue-os/bazzite-nvidia-open:stable   (switch to bazzite:stable for the RX 9070 XT)
```

## What's included

| Where | What |
|---|---|
| **In the image** | Steam, ffmpeg, git, openssh, Tailscale (enabled), VS Code, Node.js/npm, GitHub CLI, btop, Syncthing, MultiViewer |
| **Flatpaks** (auto-installed on first boot, see [`flatpaks.list`](system_files/usr/share/eirik-os/flatpaks.list)) | Zen Browser, Vesktop, Spotify, Prism Launcher, Bitwarden, Obsidian, EasyEffects, ProtonPlus, Mission Center, LocalSend, VLC |
| **First-login script** (`eirik-setup`) | Tailscale login, `ssh server` alias for `e-server`, Claude Code, Gemini CLI, VS Code Remote-SSH, GitHub login, EasyEffects mic preset, Syncthing, Arch distrobox |
| **Helper commands** | `install-resolve` (DaVinci Resolve via davincibox), `resolve-convert` (make clips Resolve-friendly with ffmpeg) |

---

## Part 1: One-time GitHub setup (do this now, from the Mac)

### 1. Create the repo
1. On GitHub: **New repository** → name it **`eirik-os`** → **Public** → don't add a README.
2. Push this folder:
   ```bash
   cd ~/Work/bazzite-custom
   rm -rf .git && git init -b main
   git add . && git commit -m "eirik-os: initial image"
   git remote add origin https://github.com/eirikhelleraknes-coder/eirik-os.git
   git push -u origin main
   ```

### 2. Create the signing key (the build fails without it)
```bash
brew install cosign
cd ~/Work/bazzite-custom
COSIGN_PASSWORD="" cosign generate-key-pair
```
- Commit **`cosign.pub`** (public, safe): `git add cosign.pub && git commit -m "add cosign.pub" && git push`
- On GitHub: **Settings → Secrets and variables → Actions → New repository secret**
  - Name: `SIGNING_SECRET`
  - Value: the full contents of `cosign.key`
- ⚠️ **Never commit `cosign.key`.** It's already in `.gitignore`. Store a copy in Bitwarden.

### 3. Build the image
- **Actions** tab → enable workflows → **Build container image** → **Run workflow**.
- Takes ~15-30 min. After that it rebuilds automatically every day and on every push.
- Check **your profile → Packages → eirik-os** and make sure it's **Public**.
  The installer has to download it without logging in.

### 4. Build the ISO
- **Actions** → **Build disk images** → **Run workflow** → platform **amd64**.
- When it's done, download the `anaconda-iso` artifact from the run page. That's your installer ISO.
- You only need a new ISO if the installer itself breaks. An installed system always pulls the latest image.

---

## Part 2: Day one at home

1. Flash the ISO to a USB stick (≥ 8 GB) with **Fedora Media Writer** or **balenaEtcher**.
2. Boot from USB (F12/F8/Del at startup) and install: pick the disk, create your user.
3. Reboot and log in. Then:
   - Apps start installing in the background (Zen, Vesktop, Spotify...).
   - A terminal opens with **`eirik-setup`**. Follow the prompts (Tailscale link, server username, GitHub login).
4. Manual bits the script reminds you about:
   - **Bitwarden** → Settings → enable **SSH agent** → add your SSH key → log out/in → `ssh server`
   - Run `claude` and `gemini` once to log in
   - **EasyEffects** → Presets → Input → load **Mic-NoiseSuppression** → enable "start at login"
   - **Steam** → log in
   - **DaVinci Resolve**: download it from Blackmagic, then `install-resolve ~/Downloads/DaVinci_Resolve_*_Linux.zip`

---

## Everyday use

| Task | Command |
|---|---|
| Update everything (OS, Flatpaks, distroboxes) | `ujust update` (it also updates automatically) |
| Roll back a bad update | Choose the previous entry in the boot menu, or `sudo bootc rollback` |
| SSH to the home server | `ssh server` |
| Edit server files in VS Code | `F1` → *Remote-SSH: Connect to Host* → `server` |
| Tinker in Arch | `distrobox enter arch` (then `pacman`, AUR helpers...) |
| Convert clips for Resolve | `resolve-convert *.mp4` |
| Redo the setup | `eirik-setup` (or `eirik-setup --force`) |

## Changing the image

- **Add a Flatpak:** add its ID to [`flatpaks.list`](system_files/usr/share/eirik-os/flatpaks.list) and push. It installs on the next boot after the update.
- **Add a system package:** add it to `dnf5 install` in [`build.sh`](build_files/build.sh) and push.
- You can edit these right on github.com from your phone.

## 🔁 GPU swap: NVIDIA → RX 9070 XT

1. In [`Containerfile`](Containerfile), change `FROM ghcr.io/ublue-os/bazzite-nvidia-open:stable` to `FROM ghcr.io/ublue-os/bazzite:stable`, then push.
2. Wait for the build (Actions tab ✅), then on the PC: `ujust update` and shut down.
3. Swap the card and boot. Done, no reinstall.

> If your current NVIDIA card is a GTX 10-series or older, use `bazzite-nvidia:stable` instead of `bazzite-nvidia-open:stable`.

## Testing before December (optional)

Test the ISO in a VM. On an Apple Silicon Mac this is limited (the image is x86_64 and emulation is slow), so the most reliable test is a spare x86 PC or a friend's machine. At minimum, check that the **Build container image** action is green ✅.

---
Based on [ublue-os/image-template](https://github.com/ublue-os/image-template).
