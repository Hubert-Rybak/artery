#!/bin/sh
# Build the native window and keep its renderer next to the executable.
set -eu
cd "$(dirname "$0")/.."
version=v29.0.1.1
arch=$(uname -m)
case "$arch" in
    x86_64) sha=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
    aarch64) sha=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
    *) echo "Unsupported wgpu-native architecture $arch" >&2; exit 1 ;;
esac
for tool in blood git curl unzip sha256sum patchelf; do
    command -v "$tool" >/dev/null || { echo "Install $tool first" >&2; exit 1; }
done
if [ -n "${CC:-}" ]; then
    compiler=$(command -v "$CC") || { echo "Compiler not found: $CC" >&2; exit 1; }
else
    compiler=$(command -v clang-19 || command -v clang) || {
        echo "Install Clang 19 or newer, or set CC to its path" >&2; exit 1;
    }
fi
case "$compiler" in /*) ;; *) compiler=$PWD/$compiler ;; esac
root=$PWD/build
prefix=$root/wgpu-$version
archive=$root/wgpu-linux-$arch-$version.zip
mkdir -p "$prefix/bin"
if ! printf '%s  %s\n' "$sha" "$archive" | sha256sum --check --status 2>/dev/null; then
    curl -fLSs --retry 3 "https://github.com/gfx-rs/wgpu-native/releases/download/$version/wgpu-linux-$arch-release.zip" -o "$archive"
fi
printf '%s  %s\n' "$sha" "$archive" | sha256sum --check
unzip -oq "$archive" 'include/*' 'lib/libwgpu_native.so' -d "$prefix"
# Blood treats the directory above bin as a trusted header root.
ln -sf "$compiler" "$prefix/bin/clang"
cat > "$prefix/bin/wgpu-clang" <<'WRAPPER'
#!/bin/sh
set -eu
bin=$(dirname "$0")
exec "$bin/clang" -DUI_LINUX_HAS_SHELL=1 -DUI_LINUX_HAS_WGPU=1 -DUI_LINUX_HAS_TEXT=1 \
    -I"$bin/../include" -L"$bin/../lib" -Wl,-rpath,"$bin/../lib" "$@"
WRAPPER
chmod +x "$prefix/bin/wgpu-clang"
blood pkg fetch
BLOOD_CC="$prefix/bin/wgpu-clang" blood build --release --frozen -o "$root/artery"
cp "$prefix/lib/libwgpu_native.so" "$root/"
patchelf --set-rpath '$ORIGIN' "$root/artery"
echo "Run ./build/artery [folder]"
