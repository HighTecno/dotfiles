set -e
echo "=== HYPRLAND FULL SETUP ==="
sudo pacman -Syu --noconfirm
sudo pacman -S --noconfirm \
    hyprland \
    hyprpaper \
    hyprlock \
    hypridle \
    hyprpolkitagent \
    xdg-desktop-portal-hyprland \
    qt6-wayland \
    qt5-wayland
sudo pacman -S --noconfirm \
    waybar \
    dunst \
    rofi \
    papirus-icon-theme
sudo pacman -S --noconfirm \
    kitty \
    dolphin \
    ark \
    kdegraphics-thumbnailers
# sudo pacman -S --noconfirm \
#    wl-clipboard \
#    cliphist
sudo pacman -S \ 
    pipewire \
    pipewire-alsa \
    pipewire-pulse \
    pipewire-jack \
    wireplumber \
    playerctl \
    pavucontrol
sudo pacman -S --noconfirm \
    brightnessctl
sudo pacman -S --noconfirm \
    networkmanager \
    network-manager-applet
sudo pacman -S --noconfirm \
    bluez \
    bluez-utils \
    blueman
sudo pacman -S --noconfirm \
    ttf-jetbrains-mono-nerd \
    ttf-dejavu \
    ttf-liberation \
    noto-fonts \
    noto-fonts-emoji \
    noto-fonts-cjk \
    ttf-font-awesome
sudo pacman -S --noconfirm \
    gnome-themes-extra \
    gsettings-desktop-schemas \
    nwg-look
sudo pacman -S --noconfirm \
    jq \
    inotify-tools \
    socat \
    python-requests \
    libnotify \
    swappy
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now NetworkManager.service
systemctl --user enable --now pipewire.service
systemctl --user enable --now pipewire-pulse.service
systemctl --user enable --now wireplumber.service
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-Dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
echo ""
echo "=== INSTALL COMPLETE ==="
echo ""
echo "Next steps:"
echo "  1. Log out and back into Hyprland to start fresh services"
echo "  2. Copy config.rasi + theme.rasi to ~/.config/rofi/"
echo "  3. Set your wallpaper in ~/.config/hypr/hyprpaper.conf"
echo "  4. Add to hyprland.conf:"
echo "       exec-once = systemctl --user start hyprpolkitagent"
echo "       exec-once = hyprpaper"
echo "       exec-once = waybar"
echo "       exec-once = dunst"
echo "       exec-once = wl-paste --type text --watch cliphist store"
echo "       exec-once = wl-paste --type image --watch cliphist store"
echo "       windowrulev2 = noanim, class:^(rofi)$"
