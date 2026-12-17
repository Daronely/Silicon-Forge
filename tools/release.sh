#!/usr/bin/env bash
set -euo pipefail
umask 022
cd "$(dirname "$0")/.."
version=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
test -n "$version"
mkdir -p build
godot --headless --import
for suite in run layout campaign; do godot --headless -s "tests/$suite.gd"; done
godot --headless --export-release Windows build/SiliconForge.exe
godot --headless --export-release Linux build/silicon-forge
pkg=$(mktemp -d)
trap 'rm -rf "$pkg"' EXIT
chmod 755 "$pkg"
install -Dm755 build/silicon-forge "$pkg/usr/games/silicon-forge"
install -Dm644 assets/forge.svg "$pkg/usr/share/icons/hicolor/scalable/apps/silicon-forge.svg"
mkdir -p "$pkg/DEBIAN" "$pkg/usr/share/applications" "$pkg/usr/share/doc/silicon-forge"
install -m644 docs/*.txt "$pkg/usr/share/doc/silicon-forge"
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: silicon-forge
Version: $version
Maintainer: Silicon Forge <Daronely@users.noreply.github.com>
Architecture: amd64
Section: games
Priority: optional
Depends: libc6 (>= 2.34), libstdc++6, libgcc-s1, libx11-6, libxcursor1, libxinerama1, libxrandr2, libxi6, libgl1
Recommends: libpulse0
Installed-Size: $(du -sk "$pkg/usr" | cut -f1)
Description: Build a PC and grow a data center
 Single-player 3D simulation in Persian and English.
CONTROL
cat > "$pkg/usr/share/applications/silicon-forge.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Silicon Forge
Name[fa]=سیلیکون فورج
Exec=/usr/games/silicon-forge
Icon=silicon-forge
Terminal=false
Categories=Game;Simulation;
DESKTOP
dpkg-deb --root-owner-group -Zxz -z3 --build "$pkg" build/SiliconForge-amd64.deb
cd build
sha256sum SiliconForge.exe SiliconForge-amd64.deb > SHA256SUMS.txt
