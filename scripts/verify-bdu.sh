#!/bin/sh
# Usage: ./scripts/verify-bdu.sh /path/to/blood-checkout
# Compare our read-only subset with the exact source at the pinned revision.
set -eu
upstream=$(git -C "${1:?Pass a Blood checkout containing v0.0.28}" rev-parse --show-toplevel)
cd "$(dirname "$0")/../vendor/bdu"
commit=c3b7430d145ebedb7248e0b92a86780d14c8c211
git -C "$upstream" cat-file -e "$commit^{commit}"
git -C "$upstream" show "$commit:LICENSE" | cmp LICENSE -
for source in model.blood scan.blood scan/entries.blood scan/tree.blood scan/walk.blood; do
    git -C "$upstream" show "$commit:apps/bdu/$source" | cmp "$source" -
done

compare_subset() {
    git -C "$upstream" show "$commit:apps/bdu/$1" | sed -n "$2" | cmp "$3" -
}

compare_subset fmt.blood '3,4p;10,123p;278,293p;325,329p;382,391p' fmt.blood
compare_subset hardlink.blood '1,238p;330,452p' hardlink.blood
compare_subset report.blood '3,4p;16,18p;64,68p' path.blood
echo "Verified bdu source and license at $commit"
