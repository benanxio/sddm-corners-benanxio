#!/bin/sh
# Installs the theme. Usage: ./install.sh [--lang auto|en|es]   (run as your user)
set -eu
cd "$(dirname "$0")"

lang=auto
if [ "${1:-}" = "--lang" ]; then lang=${2:?missing language}; fi
case "$lang" in auto|en|es) ;; *) echo "unknown language: $lang" >&2; exit 1 ;; esac

name=corners-benanxio
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    esc=$(printf '\033'); accent="${esc}[38;2;180;190;254m"; bold="${esc}[1m"; reset="${esc}[0m"
else
    accent=""; bold=""; reset=""
fi
step() { printf '\n%s[%s/3]%s %s%s%s\n' "$accent" "$1" "$reset" "$bold" "$2" "$reset"; }
printf '\n%s%scorners-benanxio%s // login theme\n' "$bold" "$accent" "$reset"
dest=/usr/share/sddm/themes/$name
deps="sddm qt6-qtdeclarative qt6-qtsvg qt6-qt5compat qt6-qtmultimedia qt6-qtimageformats atkinson-hyperlegible-next-fonts"

step 1 "Dependencies"
missing=""
for p in $deps; do rpm -q "$p" >/dev/null 2>&1 || missing="$missing $p"; done
# dnf asks before installing: review the list
[ -z "$missing" ] || sudo dnf install $missing

step 2 "Backgrounds"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -r corners/. "$work/"

names=""; types=""; paths=""
while IFS='|' read -r bg type file sum url; do
    case "$bg" in ''|\#*) continue ;; esac
    target="$work/backgrounds/$file"
    if [ -n "$url" ] && [ ! -f "$target" ]; then
        curl -fsSL --proto '=https' -o "$target" "$url" || rm -f "$target"
    fi
    if [ -f "$target" ] && echo "$sum  $target" | sha256sum -c --status; then
        [ "$type" = asset ] && continue
        names="$names$bg,"; types="$types$type,"; paths="${paths}backgrounds/$file,"
    else
        echo "skipping background $bg (not downloaded or checksum mismatch)" >&2
        rm -f "$target"
    fi
done < "${BACKGROUNDS_LIST:-remote-backgrounds.list}"

cat > "$work/theme.conf.user" <<CONF
[General]
Language="$lang"
BackgroundNames="${names}glacier,leaves"
BackgroundTypes="${types}image,image"
BackgroundPaths="${paths}backgrounds/glacier.webp,backgrounds/leaves.webp"
CONF

step 3 "Install"
sudo rm -rf "$dest"
sudo mkdir -p "$dest"
sudo cp -r "$work/." "$dest/"
sudo chmod -R u=rwX,go=rX "$dest"
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=%s\n' "$name" | sudo tee /etc/sddm.conf.d/10-tema.conf >/dev/null
# installing a theme is not enough if another login manager is in charge
if ! systemctl is-enabled --quiet sddm.service 2>/dev/null; then
    sudo systemctl enable --force sddm.service
    echo "SDDM enabled as the login manager (applies after reboot)."
    echo "To go back: sudo systemctl enable --force <previous, e.g. gdm>"
fi

printf '\n%s%sDone.%s\n' "$bold" "$accent" "$reset"
echo "Reboot to see the new login screen."
echo "Installed in $dest. Preview: sddm-greeter-qt6 --test-mode --theme $dest"
