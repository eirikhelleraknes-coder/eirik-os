#!/bin/bash
# Runs inside the container build. Everything here becomes part of the OS image.
set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### ── Packages from Fedora repos ─────────────────────────────────────────────
# Already in Bazzite (listed here so the build guarantees them):
#   steam, ffmpeg, git, openssh, tailscale, distrobox
dnf5 install -y \
    git \
    openssh-clients \
    openssh-server \
    tailscale \
    nodejs \
    npm \
    gh \
    btop \
    syncthing

### ── Visual Studio Code (official Microsoft repo) ───────────────────────────
rpm --import https://packages.microsoft.com/keys/microsoft.asc
cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF
dnf5 install -y code
# Disable the repo in the final image - updates arrive via image rebuilds.
sed -i 's/^enabled=1/enabled=0/' /etc/yum.repos.d/vscode.repo

### ── MultiViewer (F1) ───────────────────────────────────────────────────────
# The download URL contains a hash, so scrape the latest .rpm link from the
# official download page. A failure here must not break the whole image.
MV_URL="$(curl -fsSL https://multiviewer.app/download \
    | grep -oE 'https://releases\.multiviewer\.app/[^"\\ ]+\.x86_64\.rpm' \
    | head -n1 || true)"
if [[ -n "${MV_URL}" ]]; then
    curl -fsSL -o /tmp/multiviewer.rpm "${MV_URL}" \
        && dnf5 install -y /tmp/multiviewer.rpm \
        || echo "WARNING: MultiViewer install failed - install the .flatpak manually"
else
    echo "WARNING: could not find MultiViewer download URL"
fi

### ── Services ───────────────────────────────────────────────────────────────
systemctl enable tailscaled.service
systemctl enable podman.socket
systemctl enable eirik-os-flatpaks.service

### ── Permissions for our helper scripts ─────────────────────────────────────
chmod +x /usr/bin/eirik-setup /usr/bin/resolve-convert /usr/bin/install-resolve \
    /usr/libexec/eirik-os/install-flatpaks.sh
