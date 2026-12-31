#!/usr/bin/env bash
# GitHub runners include Bash, curl and tar on all three platforms.
set -euo pipefail
version=$(sed -n 's/.*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
case "$RUNNER_OS/$RUNNER_ARCH" in
    Linux/X64)     target=linux-x86_64.tar.gz ;;
    Linux/ARM64)   target=linux-arm64.tar.gz ;;
    macOS/ARM64)   target=macos-arm64.tar.gz ;;
    Windows/X64)   target=windows-x86_64.zip ;;
    *) echo "Unsupported runner $RUNNER_OS/$RUNNER_ARCH" >&2; exit 1 ;;
esac
asset="blood-$version-$target"
expected=$(awk -v file="$asset" '$2 == file { print $1 }' .github/release/blood.sha256)
[[ $expected =~ ^[0-9a-f]{64}$ ]] || { echo "Missing checksum for $asset" >&2; exit 1; }
sdk="$RUNNER_TEMP/blood-sdk"
if [[ $RUNNER_OS == Windows ]]; then sdk=$(cygpath -u "$sdk"); fi
mkdir -p "$sdk"
archive="$sdk/$asset"
curl -fsSL --retry 4 --retry-all-errors "https://github.com/anomalyco/blood/releases/download/v$version/$asset" -o "$archive"
if [[ $RUNNER_OS == macOS ]]; then
    printf '%s  %s\n' "$expected" "$archive" | shasum -a 256 -c -
else
    printf '%s  %s\n' "$expected" "$archive" | sha256sum --check
fi
if [[ $RUNNER_OS == Windows ]]; then
    (cd "$sdk" && 7z x -y -bso0 -bsp0 "$asset")
    "$sdk/bin/blood.exe" --version
    cygpath -w "$sdk/bin" >> "$GITHUB_PATH"
    echo "BLOOD_SDK=$(cygpath -w "$sdk")" >> "$GITHUB_ENV"
else
    tar -xzf "$archive" -C "$sdk"
    "$sdk/blood" --version
    echo "$sdk" >> "$GITHUB_PATH"
    echo "BLOOD_SDK=$sdk" >> "$GITHUB_ENV"
fi
