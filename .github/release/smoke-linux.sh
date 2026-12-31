#!/usr/bin/env bash
set -euo pipefail
"$1" "$PWD/assets" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
timeout 30s xdotool search --sync --onlyvisible --name '^Artery$'
# The window is opened before the scanner finishes. Exercise the event loop.
xdotool key F5
sleep 2
kill -0 "$pid"
xdotool search --onlyvisible --name '^Artery$'
