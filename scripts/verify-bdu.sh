#!/bin/sh
# Usage: ./scripts/verify-bdu.sh /path/to/blood-checkout
# Verify both the pinned bdu source subset and the small Artery integration.
set -eu
upstream=$(git -C "${1:?Pass a Blood checkout containing v0.0.28}" rev-parse --show-toplevel)
cd "$(dirname "$0")/../vendor/bdu"
commit=c3b7430d145ebedb7248e0b92a86780d14c8c211
git -C "$upstream" cat-file -e "$commit^{commit}"
git -C "$upstream" show "$commit:LICENSE" | cmp LICENSE -
# Hash only the normalized patch, excluding paths and timestamps. On a
# mismatch, show the full diff for review. preview.blood is Artery code.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for source in model.blood scan.blood scan/entries.blood scan/tree.blood scan/walk.blood; do
    git -C "$upstream" show "$commit:apps/bdu/$source" > "$tmp/upstream"
    git diff --no-index --no-ext-diff --no-color --no-indent-heuristic --diff-algorithm=myers \
        -U2 "$tmp/upstream" "$source" > "$tmp/diff" || test "$?" -eq 1
    echo "$source" >> "$tmp/changes"
    sed '1,4d' "$tmp/diff" >> "$tmp/changes"
done
expected=517f211afdd3c5feec3c217a9f00e11354b441f6
actual=$(git hash-object "$tmp/changes")
if [ "$actual" != "$expected" ] || [ "${2:-}" = "--diff" ]; then
    cat "$tmp/changes"
    echo "Scanner changes relative to $commit have digest $actual"
    test "$actual" = "$expected" || exit 1
fi

compare_subset() {
    git -C "$upstream" show "$commit:apps/bdu/$1" | sed -n "$2" | cmp "$3" -
}

compare_subset fmt.blood '3,4p;10,123p;278,293p;325,329p;382,391p' fmt.blood
compare_subset hardlink.blood '1,238p;330,452p' hardlink.blood
compare_subset report.blood '3,4p;16,18p;64,68p' path.blood
echo "Verified bdu source and license at $commit"
