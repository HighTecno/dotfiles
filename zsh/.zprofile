# ============================================================
# ~/.zprofile — Login shell environment
# ============================================================

# ------------------------------------------------------------
# PATH setup (IMPORTANT: login-level PATH only)
# ------------------------------------------------------------

export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"

# ------------------------------------------------------------
# Global environment variables
# ------------------------------------------------------------

export EDITOR="nvim"
export VISUAL="nvim"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# ------------------------------------------------------------
# XDG base directories
# ------------------------------------------------------------

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"

# ------------------------------------------------------------
# GUI session environment (Wayland / Hyprland etc.)
# ------------------------------------------------------------

export MOZ_ENABLE_WAYLAND=1
export QT_QPA_PLATFORM=wayland
export SDL_VIDEODRIVER=wayland

# ------------------------------------------------------------
# Start graphical session (only if needed)
# ------------------------------------------------------------

export PATH="$HOME/.elan/bin:$PATH"

# Keep this last: exec replaces the shell, so nothing below it would run.
if [[ -z $DISPLAY && -z $WAYLAND_DISPLAY && $(tty) = /dev/tty1 ]]; then
  print "1) niri (default)  2) Hyprland  3) shell"
  read -k1 "c?> "; print
  case $c in
    2) exec start-hyprland ;;
    3) ;;
    # -l: we are already a login shell, so niri-session must not start another
    *) exec niri-session -l ;;
  esac
fi
