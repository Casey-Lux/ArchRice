#!/bin/sh
# Arranque de Qtile (X11)

# Teclado
if command -v setxkbmap >/dev/null 2>&1; then
    setxkbmap latam &
fi

# DPI y resolución
if command -v xrandr >/dev/null 2>&1; then
    xrandr --dpi 96 &
    output="${XRANDR_OUTPUT:-$(xrandr --query 2>/dev/null | awk '/ connected/ {print $1; exit}')}"
    mode="${XRANDR_MODE:-1366x768}"
    if [ -n "$output" ]; then
        (
            xrandr --output "$output" --mode "$mode" 2>/dev/null \
                || xrandr --output "$output" --auto 2>/dev/null
        ) &
    fi
fi

# Wallpaper
if [ -x "$HOME/wallpapers/wallpaper.py" ]; then
    "$HOME/wallpapers/wallpaper.py" &
elif [ -f "$HOME/wallpapers/wallpaper.py" ]; then
    python3 "$HOME/wallpapers/wallpaper.py" &
fi

# Picom
if command -v picom >/dev/null 2>&1; then
    picom --config "$HOME/.config/picom/picom.conf" &
fi
