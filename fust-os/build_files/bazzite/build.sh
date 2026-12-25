#!/usr/bin/env bash
#
# Orchestration script for the core/desktop build of Bazzite.
#
set -xeuo pipefail

echo "--- Starting core build (BUILD_LITE=${BUILD_LITE:-FALSE}) ---"

/ctx/bazzite/00-version-lock.sh
/ctx/bazzite/01-copy-brew-files.sh

cp --archive --verbose --force \
    /tmp/system_files/desktop/shared/* \
    /
# base (lite) has no desktop-specific overlay
if [[ -d /tmp/system_files/desktop/"$BASE_IMAGE_NAME" ]]; then
    cp --archive --verbose --force \
        /tmp/system_files/desktop/"$BASE_IMAGE_NAME"/* \
        /
fi

/ctx/bazzite/02-install-nonfree-firmware-blobs.sh
/ctx/bazzite/03-install-kernel-akmods.sh
/ctx/bazzite/04-initialize.sh

# Gaming layers: skipped in lite profile
if [[ "${BUILD_LITE:-FALSE}" != "TRUE" ]]; then
    /ctx/bazzite/05-valve-patches.sh
fi

/ctx/bazzite/06-global-remove.sh
/ctx/bazzite/07-install-packages.sh

# Lite profile: drop heavy packages installed by 07 that are not needed on low-RAM machines
/ctx/bazzite/06b-lite-trim.sh

if [[ "${BUILD_LITE:-FALSE}" != "TRUE" ]]; then
    /ctx/bazzite/08-install-steam-lutris.sh
fi

/ctx/bazzite/09-install-ujust-picker.sh
/ctx/bazzite/10-configure-desktops.sh
/ctx/bazzite/11-ublue-os-media-automount-udev.sh
/ctx/bazzite/13-install-fust.sh
/ctx/bazzite/12-finalize.sh

cp --archive --verbose --force \
    /tmp/system_files/overrides/* \
    /
