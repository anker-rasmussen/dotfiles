#!/usr/bin/env bash
# Install (or remove) the livery login screen for SDDM. Needs root:
#   sudo themes/livery/linux/greeter/install.sh
#   sudo themes/livery/linux/greeter/install.sh --uninstall
# The theme's code is copied, root-owned: a login screen sees passwords, so
# nothing your account can edit may run there. Your account only gets
# /var/lib/livery-greeter, which holds colours, a font and a picture.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "run this with sudo" >&2; exit 1; }
here="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
theme=/usr/share/sddm/themes/livery data=/var/lib/livery-greeter
conf=/etc/sddm.conf drop=/etc/sddm.conf.d/livery.conf saved=/etc/sddm.conf.before-livery

if [ "${1:-}" = --uninstall ]; then
    if [ -f "$saved" ]; then cp -p "$saved" "$conf"; rm -f "$saved"; fi
    rm -f "$drop"; rm -rf "$theme" "$data"
    echo "livery login screen removed; SDDM is back to its previous theme"; exit 0
fi

u="${SUDO_USER:-}"
[ -n "$u" ] && [ "$u" != root ] || { echo "run it with sudo from your own account" >&2; exit 1; }
home="$(getent passwd "$u" | cut -d: -f6)"
command -v sddm >/dev/null || { echo "SDDM is not installed" >&2; exit 1; }

install -d -m 755 "$theme"
install -m 644 "$here/Main.qml" "$here/Keyboard.qml" "$here/metadata.desktop" "$theme/"
ln -sfn "$data/theme.conf" "$theme/theme.conf"
install -d -m 755 -o "$u" -g "$(id -gn "$u")" "$data"
runuser -u "$u" -- env HOME="$home" "$home/.config/hypr/livery/bin/livery" greeter
[ -s "$data/theme.conf" ] || { echo "no theme data was written; SDDM left as it was" >&2; exit 1; }

# /etc/sddm.conf beats sddm.conf.d, so change the theme where it is set
if grep -qE '^[[:space:]]*Current=' "$conf" 2>/dev/null; then
    [ -f "$saved" ] || cp -p "$conf" "$saved"
    sed -i -E 's/^([[:space:]]*Current=).*/\1livery/' "$conf"
else
    install -d -m 755 /etc/sddm.conf.d
    printf '[Theme]\nCurrent=livery\n' > "$drop"
fi
echo "livery login screen installed; you will see it at the next logout or reboot"
