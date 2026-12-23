#!/usr/bin/env bash
set -eoux pipefail

echo "=== 04: Installing Desktop Environment, Wayland & Audio Utilities ==="
dnf5 install -y \
    niri dms dms-greeter dux-files dux-calendar \
    xdg-desktop-portal-wlr kde-connect \
    greetd fprintd fprintd-pam \
    brightnessctl grim slurp \
    pavucontrol kitty pamixer fastfetch \
    libva-intel-media-driver libva-utils \
    easyeffects lsp-plugins pipewire-module-filter-chain-lv2 \
    nautilus gvfs-mtp gvfs-smb \
    gnome-keyring gnome-keyring-pam \
    cups-pk-helper kf6-kimageformats qt6-qtimageformats qt6-qtwebsockets-devel \
    accountsservice \
    jstest-gtk joystick \
    xdg-desktop-portal-gnome xdg-desktop-portal-gtk xdg-user-dirs-gtk

dnf5 remove -y swaybg swaylock swayidle cliphist fuzzel mako dunst || true
