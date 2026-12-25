#!/usr/bin/env bash
#
# Lite desktop: install LXQt, Openbox, Xorg server, and SDDM on top of the
# desktop-less "base" image.
#
set -xeuo pipefail

echo "::group::Configure LXQt desktop"
trap 'echo "::endgroup::"' EXIT

dnf5 -y install \
    sddm \
    openbox \
    xorg-x11-server-Xorg \
    xorg-x11-drv-libinput \
    lxqt-session \
    lxqt-panel \
    lxqt-config \
    lxqt-runner \
    lxqt-policykit \
    lxqt-notificationd \
    lxqt-powermanagement \
    pcmanfm-qt \
    qterminal \
    network-manager-applet

systemctl enable sddm.service
systemctl set-default graphical.target
