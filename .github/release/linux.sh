#!/usr/bin/env bash
set -euo pipefail
case "$(uname -m)" in
    x86_64) arch=x64; deb=amd64 ;;
    aarch64) arch=arm64; deb=arm64 ;;
    *) exit 1 ;;
esac
sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends clang-19 lld-19 curl unzip patchelf \
    libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev libfreetype-dev \
    libharfbuzz-dev libfontconfig-dev mesa-vulkan-drivers libvulkan1 fonts-dejavu-core \
    desktop-file-utils xvfb xauth xdotool
export CC=clang-19
./scripts/build-linux.sh
export BLOOD_CC="$PWD/build/wgpu-v29.0.1.1/bin/wgpu-clang"
blood check --frozen
blood lint src/
blood test --frozen --engine native --release
./scripts/package-linux.sh
mkdir -p dist build/smoke
cp "build/artery-linux-$(uname -m).tar.gz" "dist/Artery-Linux-$arch.tar.gz"
cp "build/artery_${VERSION}_${deb}.deb" "dist/Artery-Linux-$arch.deb"
dpkg-deb -x "dist/Artery-Linux-$arch.deb" build/deb
desktop-file-validate build/deb/usr/share/applications/artery.desktop
tar -xzf "dist/Artery-Linux-$arch.tar.gz" -C build/smoke
export XDG_RUNTIME_DIR="$RUNNER_TEMP/xdg"
install -d -m 700 "$XDG_RUNTIME_DIR"
for app in "build/smoke/artery-linux-$(uname -m)/artery" build/deb/usr/bin/artery; do
    ldd -r "$app" | tee build/dynamic-libraries.txt
    if grep -Eq 'not found|undefined symbol' build/dynamic-libraries.txt; then exit 1; fi
    xvfb-run -a bash .github/release/smoke-linux.sh "$app"
done
# Capture a real scan using the packaged renderer, including on the ARM runner.
timeout 45s build/deb/usr/bin/artery "$PWD/assets" --headless-render build/scan.png --frames 12
test -s build/scan.png
# Starting without a path must render the chooser, even on a headless host.
timeout 45s build/deb/usr/bin/artery --headless-render build/chooser.png --frames 12
test -s build/chooser.png
