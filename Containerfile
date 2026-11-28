# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# ─────────────────────────────────────────────────────────────────────────────
# BASE IMAGE  — Bazzite KDE
#
#   NVIDIA (RTX 20-series or newer)  -> ghcr.io/ublue-os/bazzite-nvidia-open:stable
#   NVIDIA (GTX 10-series or older)  -> ghcr.io/ublue-os/bazzite-nvidia:stable
#   AMD / Intel  (e.g. RX 9070 XT)   -> ghcr.io/ublue-os/bazzite:stable
#
# GPU SWAP: when you install the RX 9070 XT, change the line below to
#   ghcr.io/ublue-os/bazzite:stable
# push to GitHub, wait for the build, then run `ujust update` and reboot.
# ─────────────────────────────────────────────────────────────────────────────
FROM ghcr.io/ublue-os/bazzite-nvidia-open:stable

### [IM]MUTABLE /opt
## MultiViewer's RPM installs into /opt, so /opt must be part of the image.
RUN rm /opt && mkdir /opt

### MODIFICATIONS — see build_files/build.sh
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint
