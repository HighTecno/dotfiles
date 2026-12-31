#!/bin/sh
# Reload Hyprland only when the DMS animation settings change
# (settings.json is rewritten for every DMS setting, so filter first).
settings="$HOME/.config/dms/settings.json"
state="${XDG_RUNTIME_DIR:-/tmp}/hypr-dms-anim.state"
cur=$(grep -oE '"(animationDuration|reduceMotion)"[[:space:]]*:[[:space:]]*[^,}]*' "$settings" 2>/dev/null | tr -d ' \n')
[ "$cur" = "$(cat "$state" 2>/dev/null)" ] && exit 0
printf '%s' "$cur" > "$state"
hyprctl reload >/dev/null
