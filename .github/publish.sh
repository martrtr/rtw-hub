#!/usr/bin/env bash
# Keep stable object URLs across catalog versions. Release the root last.
set -euo pipefail
pages=$(bash "$(dirname -- "${BASH_SOURCE[0]}")/catalog-pages.sh" "$1/index.json" "$GITHUB_RUN_NUMBER")
cd "$1"
export GH_REPO="$GITHUB_REPOSITORY"
api="repos/$GH_REPO"
tag="snapshot-$GITHUB_RUN_NUMBER"
current() {
    local head
    head=$(gh api "$api/branches/main" --jq .commit.sha) || exit 1
    [[ "$head" == "$CATALOG_REVISION" ]]
}
check_predecessor() {
    local latest
    latest=$(gh api "$api/releases/latest" --jq .tag_name)
    [[ "$latest" =~ ^snapshot-([1-9][0-9]{0,14})$ ]]
    if (( GITHUB_RUN_NUMBER < BASH_REMATCH[1] )); then
        echo "Superseded by $latest"
        exit 0
    fi
    if [[ "$latest" != "$tag" ]]; then
        if [[ "$latest" != "snapshot-$PREVIOUS_SEQUENCE" ||
            $(gh api "$api/commits/$latest" --jq .sha) != "$PREVIOUS_REVISION" ]]; then
            echo "The previously published snapshot changed. Rebuild the catalog." >&2
            exit 1
        fi
    fi
}
if ! current; then echo "Superseded by a newer commit"; exit 0; fi

if ! gh release view objects >/dev/null 2>&1; then
    gh release create objects --target "$CATALOG_REVISION" --prerelease --title "Catalog files" \
        --notes "Content-addressed RTWs, images and index pages. Use the latest signed index to choose files."
fi
id=$(gh api "$api/releases/tags/objects" --jq .id)
state=$(mktemp)
history=$(mktemp)
trap 'rm -f "$state" "$history"' EXIT
gh api --paginate "$api/releases/$id/assets?per_page=100" | jq -cs 'add' > "$state"
while IFS=$'\t' read -r file digest bytes; do
    hash=$(sha256sum -- "$file")
    [[ "sha256:${hash%% *}" == "$digest" && $(wc -c < "$file") -eq "$bytes" ]]
    jq -c '.[] | (.history // [])[] | .file' "$file"
done <<< "$pages" > "$history"
jq -ne --slurpfile history "$history" --slurpfile state "$state" '
    ($state[0] | map({key: .name, value: .}) | from_entries) as $objects
    | all($history[];
        . as $file
        | if (.digest | test("\\Asha256:[0-9a-f]{64}\\z"))
            and .file == (.digest[7:] + ".rtw")
            and (.bytes | type == "number" and . == floor and . >= 1 and . <= 268435456)
          then $objects[$file.file] as $asset
            | if $asset.state == "uploaded" and $asset.digest == $file.digest and $asset.size == $file.bytes
              then true
              else error("Missing or mismatched historical archive: " + $file.file)
              end
          else error("Invalid historical archive descriptor")
          end)
' >/dev/null
for path in *; do
    [[ "$path" != index.json ]] || continue
    digest="sha256:${path%%.*}"
    asset=$(jq -c --arg name "$path" '.[] | select(.name == $name)' "$state")
    # GitHub can leave an empty starter asset when an upload fails.
    if [[ $(jq -r '.state' <<< "$asset") == starter ]]; then
        asset_id=$(jq -er '.id' <<< "$asset")
        gh api --method DELETE "$api/releases/assets/$asset_id"
        asset=
    fi
    if [[ -z "$asset" ]]; then
        gh release upload objects "$path"
        asset=$(gh api --paginate "$api/releases/$id/assets?per_page=100" |
            jq -c --arg name "$path" '.[] | select(.name == $name)')
    fi
    [[ $(jq -er '.digest' <<< "$asset") == "$digest" ]] || { echo "Remote digest mismatch for $path" >&2; exit 1; }
done

check_predecessor
if ! current; then echo "Superseded by a newer commit"; exit 0; fi

if release=$(gh release view "$tag" --json isDraft,targetCommitish); then
    if [[ $(jq -r .isDraft <<< "$release") == true ]]; then
        [[ $(jq -r .targetCommitish <<< "$release") == "$CATALOG_REVISION" ]]
        gh release upload "$tag" index.json --clobber
        check_predecessor
        if ! current; then echo "Superseded by a newer commit"; exit 0; fi
        gh release edit "$tag" --draft=false --latest
    else
        [[ $(gh api "$api/commits/$tag" --jq .sha) == "$CATALOG_REVISION" ]]
        gh release download "$tag" --pattern index.json --output - | cmp - index.json
    fi
    exit 0
fi
gh release create "$tag" index.json --target "$CATALOG_REVISION" --latest \
    --title "RTW Hub · Snapshot $GITHUB_RUN_NUMBER" \
    --notes "Signed main catalog for $CATALOG_REVISION. Download the referenced files from the objects release."
