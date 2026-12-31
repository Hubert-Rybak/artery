#!/usr/bin/env bash
set -euo pipefail
export MACOSX_DEPLOYMENT_TARGET=15.0
xcodebuild -version
blood pkg fetch
blood check --frozen
blood test --frozen --engine native --release

app=build/Artery.app
contents="$app/Contents"
icons=build/Artery.iconset
mkdir -p "$contents/MacOS" "$contents/Resources/licenses" "$icons" dist
blood build --release --frozen -o "$contents/MacOS/Artery"
lipo "$contents/MacOS/Artery" -verify_arch arm64
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" packaging/artery-icon.png --out "$icons/icon_${size}x${size}.png" >/dev/null
    sips -z "$((size*2))" "$((size*2))" packaging/artery-icon.png --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$contents/Resources/Artery.icns"
for file in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do
    cp "$BLOOD_SDK/$file" "$contents/Resources/licenses/blood-$file"
done
sed "s/@VERSION@/$VERSION/g" packaging/Info.plist > "$contents/Info.plist"
plutil -lint "$contents/Info.plist"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose "$app"
ditto -c -k --keepParent "$app" dist/Artery-macOS-arm64.zip
ditto -x -k dist/Artery-macOS-arm64.zip build/extracted
codesign --verify --strict --verbose build/extracted/Artery.app
binary=build/extracted/Artery.app/Contents/MacOS/Artery
otool -L "$binary"
# Some hosted Mac VMs have no Metal device. Detect support before launching.
device=$(xcrun swift -e 'import Metal; print(MTLCreateSystemDefaultDevice()?.name ?? "")')
if [[ -n "$device" ]]; then
    echo "Rendering on $device"
    "$binary" "$PWD/assets" --headless-render "$PWD/build/scan.png" --frames 12
    "$binary" --headless-render "$PWD/build/chooser.png" --frames 12
    test -s build/scan.png
    test -s build/chooser.png
    sips -g pixelWidth -g pixelHeight build/scan.png build/chooser.png
else
    echo "::notice::No Metal device on this runner. Signature and native tests passed, rendering unavailable."
fi
