#!/usr/bin/env bash
# Called only by the tag job after all four native builders have succeeded.
set -euo pipefail
tag=$GITHUB_REF_NAME
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ $(gh api "repos/$GITHUB_REPOSITORY/commits/$tag" --jq .sha) == "$GITHUB_SHA" ]]
assets=(
    Artery-Linux-arm64.deb Artery-Linux-arm64.tar.gz
    Artery-Linux-x64.deb Artery-Linux-x64.tar.gz
    Artery-Windows-x64-Setup.exe Artery-Windows-x64.zip
    Artery-macOS-arm64.zip
)
notes="$RUNNER_TEMP/notes.md"
sed "s/@TAG@/$tag/g" packaging/release-notes.md > "$notes"
cd dist
for asset in "${assets[@]}"; do
    [[ -s $asset ]] || { echo "Missing package $asset" >&2; exit 1; }
done
sha256sum "${assets[@]}" > SHA256SUMS.txt
assets+=(SHA256SUMS.txt)
if draft=$(gh release view "$tag" --json isDraft --jq .isDraft 2>/dev/null); then
    [[ $draft == true ]] || { echo "Refusing to overwrite published $tag" >&2; exit 1; }
else
    gh release create "$tag" --verify-tag --draft --title "Artery ${tag#v}" --notes-file "$notes"
fi
gh release upload "$tag" "${assets[@]}" --clobber
# Verify what GitHub stored while the release is still private.
verify=$(mktemp -d)
gh release download "$tag" --dir "$verify"
for asset in "${assets[@]}"; do cmp "$asset" "$verify/$asset"; done
[[ $(find "$verify" -type f | wc -l) == "${#assets[@]}" ]]
gh release edit "$tag" --draft=false --latest --notes-file "$notes"
