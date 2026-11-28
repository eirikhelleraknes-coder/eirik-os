#!/usr/bin/env bash
# Installs every Flatpak in /usr/share/eirik-os/flatpaks.list (system-wide).
# Re-runs automatically whenever the list in the image changes.
set -euo pipefail

LIST=/usr/share/eirik-os/flatpaks.list
STATE_DIR=/var/lib/eirik-os
STAMP="${STATE_DIR}/flatpaks.sha256"

mkdir -p "${STATE_DIR}"
CURRENT="$(sha256sum "${LIST}" | cut -d' ' -f1)"
if [[ -f "${STAMP}" && "$(cat "${STAMP}")" == "${CURRENT}" ]]; then
    echo "Flatpak list unchanged - nothing to do."
    exit 0
fi

flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

mapfile -t APPS < <(grep -vE '^\s*(#|$)' "${LIST}")
FAILED=0
for app in "${APPS[@]}"; do
    echo ">> Installing ${app}"
    flatpak install --system --noninteractive --or-update flathub "${app}" || FAILED=1
done

# Only mark done if everything succeeded, so failures retry next boot.
if [[ "${FAILED}" -eq 0 ]]; then
    echo "${CURRENT}" > "${STAMP}"
fi
exit "${FAILED}"
