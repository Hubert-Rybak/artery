#!/usr/bin/env bash
# Run only under a dedicated xvfb-run display, once for each packaged app.
set -euo pipefail
if xdotool search --name '^Artery$' >/dev/null 2>&1; then
    echo "Expected an empty Xvfb display" >&2
    exit 1
fi
temp=$(mktemp -d)
scope="$temp/scan"
target="$scope/Disposable"
mkdir -p "$target/nested" "$temp/outside"
echo keep > "$temp/outside/marker"
echo sample > "$target/nested/.hidden"
ln -s "$temp/outside" "$target/link"
"$1" "$scope" &
pid=$!
cleanup() {
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    rm -rf -- "$temp"
}
trap cleanup EXIT
window=$(timeout 30s xdotool search --sync --onlyvisible --name '^Artery$')
xdotool windowfocus "$window" windowsize "$window" 1240 800
# The only entry in this temporary scan is a disposable directory. First
# cancel the confirmation, then confirm and require the filesystem change.
sleep 2
xdotool mousemove --window "$window" 90 267 click 1 sleep .5 key Delete sleep .5 key Escape
sleep .5
test -f "$target/nested/.hidden"
xdotool key Delete sleep .7 mousemove --window "$window" 736 502 click 1
for i in {1..100}; do
    if [[ ! -e "$target" ]]; then break; fi
    kill -0 "$pid"
    sleep .1
done
test ! -e "$target"
test -d "$scope"
grep -qx keep "$temp/outside/marker"
# Deletion refreshes the view. A second scan of the empty root must work.
xdotool sleep .5 key F5 sleep 1
kill -0 "$pid"
xdotool search --onlyvisible --name '^Artery$'
