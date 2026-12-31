#!/usr/bin/env bash
# =============================================================================
# SWAY FULL SETUP — GENTOO
# Translated from hyprland.bash (Arch/pacman) → Sway/Portage
#
# Usage:
#   chmod +x sway_gentoo_setup.bash && sudo ./sway_gentoo_setup.bash
#
# Assumes:
#   - Gentoo with systemd (if you use OpenRC, see comments below)
#   - Portage only — no overlays needed (swaync is in ::gentoo since ~2024)
#   - Running as root, or a user with full sudo
# =============================================================================

set -e

echo ""
echo "=== SWAY FULL SETUP (GENTOO) ==="
echo ""

# =============================================================================
# STEP 1 — WRITE USE FLAGS
# =============================================================================
# All USE flag overrides go into /etc/portage/package.use/sway-setup
# so they're grouped, auditable, and easy to remove later.

USE_FILE="/etc/portage/package.use/sway-setup"
echo "--- Writing USE flags to ${USE_FILE} ---"

mkdir -p /etc/portage/package.use

cat > "${USE_FILE}" << 'EOF'
# --- SwayFX / Wayland core (drop-in Sway replacement with blur, rounding, shadows) ---
gui-wm/swayfx     swaybar tray wallpapers

# --- Waybar ---
gui-apps/waybar   tray pulseaudio upower network bluetooth

# --- rofi (wayland fork lives at x11-misc/rofi with USE=wayland) ---
x11-misc/rofi     wayland

# --- Qt Wayland support ---
dev-qt/qtbase:6   gui widgets
dev-qt/qtbase:5   gui widgets

# --- PipeWire audio stack ---
media-video/pipewire   alsa jack sound-server pulseaudio gstreamer v4l
media-video/wireplumber  pipewire

# --- NetworkManager ---
net-misc/networkmanager  bluetooth wifi ppp

# --- bluez ---
net-wireless/bluez  mesh midi obex

# --- kitty (GPU terminal, needs OpenGL) ---
x11-terms/kitty  opengl

# --- Dolphin ---
kde-apps/dolphin  semantic-desktop
EOF

echo "    done → ${USE_FILE}"
echo ""

# =============================================================================
# STEP 2 — SYNC & UPGRADE
# =============================================================================
echo "--- Syncing portage tree ---"
emerge --sync --quiet

echo "--- System update ---"
emerge --update --deep --newuse --quiet @world

# =============================================================================
# STEP 3 — SWAYFX CORE (drop-in Sway replacement; adds blur, rounding, shadows)
# Replaces: hyprland hyprpaper hyprlock hypridle hyprpolkitagent
#           xdg-desktop-portal-hyprland qt6-wayland qt5-wayland
# =============================================================================
echo "--- Installing SwayFX core ---"
emerge --noreplace --quiet \
    gui-wm/swayfx \
    gui-apps/swaybg \
    gui-apps/swaylock \
    gui-apps/swayidle \
    sys-auth/polkit \
    gnome-extra/polkit-gnome \
    sys-apps/xdg-desktop-portal \
    sys-apps/xdg-desktop-portal-wlr \
    dev-qt/qtwayland:6 \
    dev-qt/qtwayland:5

# =============================================================================
# STEP 4 — BAR, NOTIFICATIONS, LAUNCHER, TERMINAL
# Replaces: waybar dunst→swaync rofi kitty
# =============================================================================
echo "--- Installing bar / notifications / launcher / terminal ---"
emerge --noreplace --quiet \
    gui-apps/waybar \
    gui-apps/swaync \
    x11-misc/rofi \
    x11-terms/kitty

# =============================================================================
# STEP 5 — FILE MANAGER
# Replaces: dolphin ark kdegraphics-thumbnailers
# =============================================================================
echo "--- Installing file manager ---"
emerge --noreplace --quiet \
    kde-apps/dolphin \
    kde-apps/ark \
    kde-apps/kdegraphics-thumbnailers

# =============================================================================
# STEP 6 — THEMING
# Replaces: papirus-icon-theme gnome-themes-extra gsettings-desktop-schemas nwg-look
# =============================================================================
echo "--- Installing theming tools ---"
emerge --noreplace --quiet \
    x11-themes/papirus-icon-theme \
    gnome-base/gnome-themes-standard \
    gnome-base/gsettings-desktop-schemas \
    gui-apps/nwg-look

# =============================================================================
# STEP 7 — FONTS
# Replaces: ttf-jetbrains-mono-nerd ttf-dejavu ttf-liberation
#           noto-fonts noto-fonts-emoji noto-fonts-cjk ttf-font-awesome
# =============================================================================
echo "--- Installing fonts ---"
emerge --noreplace --quiet \
    media-fonts/jetbrains-mono \
    media-fonts/nerd-fonts \
    media-fonts/dejavu \
    media-fonts/liberation-fonts \
    media-fonts/noto \
    media-fonts/noto-emoji \
    media-fonts/fontawesome

# =============================================================================
# STEP 8 — AUDIO (PipeWire stack)
# Replaces: pipewire pipewire-alsa pipewire-pulse pipewire-jack
#           wireplumber playerctl pavucontrol
# USE flags for pipewire were set in STEP 1.
# =============================================================================
echo "--- Installing audio stack ---"
emerge --noreplace --quiet \
    media-video/pipewire \
    media-video/wireplumber \
    media-sound/playerctl \
    media-sound/pavucontrol

# =============================================================================
# STEP 9 — BACKLIGHT
# =============================================================================
echo "--- Installing brightness control ---"
emerge --noreplace --quiet \
    sys-power/brightnessctl

# =============================================================================
# STEP 10 — NETWORKING
# =============================================================================
echo "--- Installing networking ---"
emerge --noreplace --quiet \
    net-misc/networkmanager \
    gnome-extra/nm-applet

# =============================================================================
# STEP 11 — BLUETOOTH
# =============================================================================
echo "--- Installing bluetooth ---"
emerge --noreplace --quiet \
    net-wireless/bluez \
    net-wireless/blueman

# =============================================================================
# STEP 12 — UTILITIES
# Replaces: jq inotify-tools socat python-requests libnotify swappy
#           wl-clipboard cliphist (was commented out in original — included here)
# =============================================================================
echo "--- Installing utilities ---"
emerge --noreplace --quiet \
    app-misc/jq \
    sys-fs/inotify-tools \
    net-misc/socat \
    dev-python/requests \
    x11-libs/libnotify \
    media-gfx/swappy \
    gui-apps/wl-clipboard \
    gui-apps/cliphist

# =============================================================================
# STEP 13 — ENABLE SERVICES
#
# Using systemd (same as original).
# If you use OpenRC, replace with:
#   rc-service bluetooth start  &&  rc-update add bluetooth default
#   rc-service NetworkManager start  &&  rc-update add NetworkManager default
#   # pipewire/wireplumber are user-session services; no rc equivalent needed
# =============================================================================
echo "--- Enabling services ---"
systemctl enable --now bluetooth.service
systemctl enable --now NetworkManager.service

# PipeWire / WirePlumber are user-session units — run without sudo
# (this will fail if run as root; the user should run these after login)
if [ "$(id -u)" -ne 0 ]; then
    systemctl --user enable --now pipewire.service
    systemctl --user enable --now pipewire-pulse.service
    systemctl --user enable --now wireplumber.service
else
    echo "    NOTE: run the following as your regular user after first login:"
    echo "      systemctl --user enable --now pipewire.service"
    echo "      systemctl --user enable --now pipewire-pulse.service"
    echo "      systemctl --user enable --now wireplumber.service"
fi

# =============================================================================
# STEP 14 — GTK DARK THEME (gsettings)
# =============================================================================
echo "--- Applying dark GTK theme ---"
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-Dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'

# =============================================================================
echo ""
echo "=== INSTALL COMPLETE ==="
echo ""
echo "Next steps:"
echo "  1. Log out and back into Sway to start fresh services"
echo "  2. Copy config.rasi + theme.rasi to ~/.config/rofi/"
echo "  3. Set your wallpaper in ~/.config/sway/config:"
echo "       output * bg /path/to/wallpaper.jpg fill"
echo "  4. Add to ~/.config/sway/config:"
echo "       exec systemctl --user start pipewire pipewire-pulse wireplumber"
echo "       exec /usr/libexec/polkit-gnome-authentication-agent-1"
echo "       exec swaybg -i ~/wallpaper.jpg -m fill   # if not using output bg"
echo "       exec waybar"
echo "       exec swaync"
echo "       exec wl-paste --type text --watch cliphist store"
echo "       exec wl-paste --type image --watch cliphist store"
echo "       for_window [app_id=\"^rofi$\"] no_gaps, floating enable"
echo ""
echo "  Notification daemon changed: dunst → swaync"
echo "  swaync config lives at: ~/.config/swaync/config.json"
echo "  Toggle notification center: swaync-client -t"
echo ""
