#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"

echo "ShareFrame installer"
echo "===================="
echo

ok=true
check() {
    if command -v "$1" &>/dev/null; then
        printf "  ✓ %s\n" "$1"
    else
        printf "  ✗ %s  (%s)\n" "$1" "$2"
        ok=false
    fi
}

echo "Checking dependencies..."
check hyprctl "Install Hyprland"
check grim    "pacman -S grim"

# Menu picker needs at least one dmenu-compatible tool
if command -v wofi &>/dev/null || command -v rofi &>/dev/null || command -v bemenu &>/dev/null; then
    printf "  ✓ menu picker (wofi/rofi/bemenu)\n"
else
    printf "  ✗ menu picker  (pacman -S wofi  — or rofi/bemenu)\n"
    ok=false
fi

if /usr/bin/python3 -c "import gi; gi.require_version('Gtk','3.0'); from gi.repository import Gtk, GdkPixbuf, Gio" 2>/dev/null; then
    echo "  ✓ python3 + PyGObject + GTK3"
else
    echo "  ✗ python3 + PyGObject  (pacman -S python-gobject)"
    ok=false
fi

echo
if [ "$ok" = false ]; then
    echo "Missing dependencies. Install them and re-run."
    exit 1
fi

mkdir -p "$BIN_DIR"
ln -sf "${SCRIPT_DIR}/shareframe" "${BIN_DIR}/shareframe"
ln -sf "${SCRIPT_DIR}/shareframe-picker" "${BIN_DIR}/shareframe-picker"
echo "Linked:  ${BIN_DIR}/shareframe"
echo "Linked:  ${BIN_DIR}/shareframe-picker"

# Configure XDPH to use our custom picker
mkdir -p ~/.config/hypr
if [ ! -f ~/.config/hypr/xdph.conf ] || ! grep -q shareframe-picker ~/.config/hypr/xdph.conf; then
    cat > ~/.config/hypr/xdph.conf << XDPH
screencopy {
    custom_picker_binary = ${BIN_DIR}/shareframe-picker
    allow_token_by_default = true
}
XDPH
    echo "Wrote:   ~/.config/hypr/xdph.conf"
    echo "         (restart xdg-desktop-portal-hyprland to apply)"
fi

echo
echo "Done!  Usage:"
echo "  shareframe           launch the container"
echo "  shareframe grab      capture the focused window"
echo "  shareframe next      cycle windows"
echo
echo "Suggested Hyprland keybindings:"
echo '  bind = SUPER SHIFT, S, exec, shareframe'
echo '  bind = SUPER SHIFT, A, exec, shareframe grab'
echo '  bind = SUPER SHIFT, bracketright, exec, shareframe next'
echo '  bind = SUPER SHIFT, bracketleft, exec, shareframe prev'
echo
