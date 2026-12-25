#!/usr/bin/env bash
#
# Lite profile only: remove packages installed in 07-install-packages.sh
# that a low-RAM, non-gaming, non-VM system does not need.
# Does nothing unless BUILD_LITE=TRUE.
#
set -xeuo pipefail

if [[ "${BUILD_LITE:-FALSE}" != "TRUE" ]]; then
    echo "BUILD_LITE is not TRUE, skipping lite trim"
    exit 0
fi

echo "::group::Lite trim"
trap 'echo "::endgroup::"' EXIT

# Packages installed in 07-install-packages.sh that lite does not need.
# Removing only if installed, so a missing package never fails the build.
LITE_REMOVE=(
    waydroid
    rocm-opencl
    rocm-clinfo
    rocm-smi
    amdsmi
    edk2-ovmf
    libcec
    linux-cec
    inputattach-cec-units
    cockpit-podman
    cockpit-files
)

for pkg in "${LITE_REMOVE[@]}"; do
    if rpm -q "${pkg}" >/dev/null 2>&1; then
        echo "==> removing ${pkg}"
        dnf5 -y remove "${pkg}" || echo "WARN: could not remove ${pkg}"
    fi
done
