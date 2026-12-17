#!/usr/bin/env bash
# Keep stable object URLs across catalog versions. Release the root last.
set -euo pipefail
cd "$1"
export GH_REPO="$GITHUB_REPOSITORY"
api="repos/$GH_REPO"
tag="snapshot-$GITHUB_RUN_NUMBER"
current() {
    local head
    head=$(gh api "$api/commits/main" --jq .sha) || exit 1
    [[ "$head" == "$GITHUB_SHA" ]]
}
if ! current; then echo "Superseded by a newer commit"; exit 0; fi

if ! gh release view objects >/dev/null 2>&1; then
    gh release create objects --target "$GITHUB_SHA" --prerelease --title "Catalog files" \
        --notes "Content-addressed RTWs, images and index pages. Use the latest signed index to choose files."
fi
id=$(gh api "$api/releases/tags/objects" --jq .id)
state=$(mktemp)
trap 'rm -f "$state"' EXIT
gh api --paginate "$api/releases/$id/assets?per_page=100" --jq '.[] | [.name,.digest] | @tsv' > "$state"
for path in *; do
    [[ "$path" != index.json ]] || continue
    digest="sha256:${path%%.*}"
    known=$(awk -F '\t' -v name="$path" '$1==name {print $2}' "$state")
    if [[ -z "$known" ]]; then
        gh release upload objects "$path"
        known=$(gh api --paginate "$api/releases/$id/assets?per_page=100" --jq ".[] | select(.name==\"$path\") | .digest")
    fi
    [[ "$known" == "$digest" ]] || { echo "Remote digest mismatch for $path" >&2; exit 1; }
done

if ! current; then echo "Superseded by a newer commit"; exit 0; fi
if gh release view "$tag" >/dev/null 2>&1; then
    gh release download "$tag" --pattern index.json --output - | cmp - index.json
    exit 0
fi
gh release create "$tag" index.json --target "$GITHUB_SHA" --latest \
    --title "RTW Hub · Snapshot $GITHUB_RUN_NUMBER" \
    --notes "Signed main catalog for $GITHUB_SHA. Download the referenced files from the objects release."
