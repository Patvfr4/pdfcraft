#!/usr/bin/env bash
# Builds pdfcraft_<version>_amd64.deb for the club's Linux Mint computers (installed by Gidari).
#   packaging/club/deb.sh <version> <pdfcraft binary> <out dir>
set -euo pipefail
version="$1"; bin="$2"; out="$3"
here="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(mktemp -d)"
install -Dm755 "$bin" "$root/usr/bin/pdfcraft"
install -Dm644 "$here/packaging/linux/ai.storyteller.pdfcraft.desktop" "$root/usr/share/applications/ai.storyteller.pdfcraft.desktop"
install -Dm644 "$here/packaging/linux/ai.storyteller.pdfcraft.mime.xml" "$root/usr/share/mime/packages/ai.storyteller.pdfcraft.xml"
(cd "$here/assets/app-icon/hicolor" && find . -type f -name 'ai.storyteller.pdfcraft.*' | while read -r f; do
  install -Dm644 "$f" "$root/usr/share/icons/hicolor/$f"
done)
for f in LICENSE-MIT LICENSE-APACHE ATTRIBUTION.md; do install -Dm644 "$here/$f" "$root/usr/share/doc/pdfcraft/$f"; done
size="$(du -sk "$root/usr" | cut -f1)"
mkdir -p "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<CONTROL
Package: pdfcraft
Version: $version
Architecture: amd64
Maintainer: Les Labourdins d'Ustaritz <p.viel@labourdinsfoot.fr>
Installed-Size: $size
Depends: libc6 (>= 2.35), libgcc-s1, libxkbcommon0, libvulkan1 | libegl1
Recommends: cups-client, libwayland-client0, libx11-6, libx11-xcb1, libxcursor1, libxi6, libxrandr2, mesa-vulkan-drivers, xdg-desktop-portal
Section: graphics
Priority: optional
Homepage: https://github.com/Patvfr4/pdfcraft
Description: Lecteur et éditeur PDF (édition club de PdfCraft)
 Édition de PdfCraft pour les postes du club : livrets PDF interactifs de la
 FFF, sans liens communautaires ni vérification de mises à jour.
CONTROL
cat > "$root/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null && update-desktop-database -q /usr/share/applications || true
command -v update-mime-database >/dev/null && update-mime-database /usr/share/mime || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true
POST
chmod 755 "$root/DEBIAN/postinst"
mkdir -p "$out"
dpkg-deb --root-owner-group --build "$root" "$out/pdfcraft_${version}_amd64.deb"
rm -rf "$root"
