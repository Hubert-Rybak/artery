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
lipo -verify_arch arm64 "$contents/MacOS/Artery"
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
