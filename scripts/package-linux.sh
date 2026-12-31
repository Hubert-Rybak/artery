#!/bin/sh
# Assemble a portable archive, plus a desktop package on Debian.
set -eu
umask 022
cd "$(dirname "$0")/.."
for file in build/artery build/libwgpu_native.so; do
    [ -f "$file" ] || { echo "Run ./scripts/build-linux.sh first" >&2; exit 1; }
done
sdk=${BLOOD_SDK:-$(dirname "$(readlink -f "$(command -v blood)")")}
version=$(awk -F '"' '/^ *version: /{print $2; exit}' package.blood)
arch=$(uname -m)
stage=$(mktemp -d "$PWD/build/package-XXXXXX")
trap 'rm -rf "$stage"' EXIT
base="artery-linux-$arch"
portable="$stage/$base"
install -d "$portable/licenses"
install -m 755 build/artery "$portable/"
install -m 644 build/libwgpu_native.so "$portable/"
install -m 644 packaging/README-linux.txt "$portable/README.txt"
for file in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do
    install -m 644 "$sdk/$file" "$portable/licenses/blood-$file"
done
for file in LICENSE.APACHE LICENSE.MIT; do
    install -m 644 "packaging/wgpu-native/$file" "$portable/licenses/wgpu-native-$file"
done
tar --owner=0 --group=0 -C "$stage" -czf "build/$base.tar.gz" "$base"
echo "Built build/$base.tar.gz"

command -v dpkg-deb >/dev/null || exit 0
case "$arch" in
    x86_64) debarch=amd64 ;;
    aarch64) debarch=arm64 ;;
    *) exit 0 ;;
esac
pkg=$stage/debian
doc="$pkg/usr/share/doc/artery"
install -d "$pkg/DEBIAN" "$pkg/usr/lib/artery" "$pkg/usr/bin" "$doc/licenses"
install -m 755 "$portable/artery" "$pkg/usr/bin/artery"
patchelf --set-rpath '$ORIGIN/../lib/artery' "$pkg/usr/bin/artery"
install -m 644 "$portable/libwgpu_native.so" "$pkg/usr/lib/artery/"
install -Dm 644 assets/artery.svg "$pkg/usr/share/icons/hicolor/scalable/apps/artery.svg"
install -Dm 644 packaging/artery.desktop "$pkg/usr/share/applications/artery.desktop"
install -m 644 "$portable"/licenses/* "$doc/licenses/"
install -m 644 README.md "$doc/README.md"
cat > "$doc/copyright" <<'NOTICE'
Artery has no project license selected.
Blood, including bdu, is licensed under MIT.
wgpu-native is licensed under MIT or Apache 2.0.
The text of each license and third-party notices are in the licenses directory.
NOTICE
cat > "$pkg/DEBIAN/control" <<CONTROL
Package: artery
Version: $version
Architecture: $debarch
Section: utils
Priority: optional
Maintainer: Artery contributors
Homepage: https://github.com/Hubert-Rybak/artery
Depends: libc6 (>= 2.38), libgcc-s1, libatomic1, libwayland-client0, libxkbcommon0, libxcb1, libxcb-randr0, libharfbuzz0b, libfontconfig1, libfreetype6, libvulkan1
Recommends: vulkan-icd, dbus-bin
Description: Desktop disk usage analyzer written in Blood
 Explore disk use in a directory tree, jump to large files, and compare
 allocated and logical sizes in an interactive treemap.
CONTROL
dpkg-deb --root-owner-group --build "$pkg" "build/artery_${version}_${debarch}.deb"
