#!/bin/sh
# Measure a real folder without creating files inside it.
set -eu
[ "$#" -gt 0 ] || { echo "Usage: $0 FOLDER [FOLDER ...]" >&2; exit 2; }
bin=${ARTERY_BENCH:-./artery-bench}
for folder do
    [ -d "$folder" ] || { echo "Not a directory: $folder" >&2; exit 2; }
    echo "$folder"
    "$bin" "$folder" 2>&1
    totals=
    for run in 1 2 3 4 5; do
        result=$("$bin" "$folder" 2>&1) || { echo "$result" >&2; exit 1; }
        cost=$(printf '%s\n' "$result" | awk '
            /scan_us=/ {
                for (i = 1; i <= NF; i++) {
                    if ($i ~ /^(scan|index|map)_us=/) {
                        split($i, pair, "=")
                        total += pair[2]
                        n++
                    }
                }
            }
            END { if (n != 3) exit 1; printf "%.0f", total }')
        echo "run $run   $cost µs"
        totals="$totals $cost"
    done
    # Each value above is a decimal integer emitted by awk.
    printf '%s\n' $totals | sort -n | awk 'NR == 3 { printf "median  %.3f ms\n", $1 / 1000 }'
done
