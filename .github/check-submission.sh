#!/usr/bin/env bash
set -euo pipefail

base_sha=$(git -C base rev-parse HEAD)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
candidate="$temp/candidate"

check_scope() {
    local path listing='' changes="$temp/changes"
    git -C base diff --name-only --no-renames -z "$base_sha" "$1" > "$changes" || return 1
    while IFS= read -r -d '' path; do
        if [[ "$path" == catalog.json ]]; then
            continue
        fi
        if [[ "$path" =~ ^items/([a-z0-9][a-z0-9-]{0,63}/[a-z0-9][a-z0-9-]{0,63})/ &&
            ( -z "$listing" || "$listing" == "${BASH_REMATCH[1]}" ) ]]; then
            listing=${BASH_REMATCH[1]}
            continue
        fi
        return 1
    done < "$changes"
    [[ -n "$listing" ]]
}

while IFS= read -r submission; do
    number=$(jq -er .number <<< "$submission")
    head=$(jq -er .head <<< "$submission")
    actor=$(jq -er .actor <<< "$submission")
    login=$(jq -er .login <<< "$submission")
    if ! git -C base fetch --no-tags origin "refs/pull/$number/head"; then
        echo "PR #$number has no available head. It will be checked again."
        continue
    fi
    if [[ $(git -C base rev-parse FETCH_HEAD) != "$head" ]]; then
        echo "PR #$number changed. It will be checked again."
        continue
    fi
    # The merge commit preserves history, so workflow edits must be absent there too.
    if [[ -n $(git -C base rev-list -1 --full-history "$base_sha..$head" -- .github/workflows) ]]; then
        echo "PR #$number contains workflow changes in its commit history."
        continue
    fi
    if ! tree=$(git -C base merge-tree --write-tree "$base_sha" "$head"); then
        echo "PR #$number does not merge cleanly into main. It will be checked again."
        continue
    fi
    if ! check_scope "$tree"; then
        echo "PR #$number must only change one listing and its publisher registration."
        continue
    fi

    # Check the proposed merge tree as data using the pinned CLI outside that tree.
    mkdir "$candidate"
    GIT_INDEX_FILE="$temp/index" git -C base read-tree "$tree"
    GIT_INDEX_FILE="$temp/index" git -C base checkout-index --all --prefix="$candidate/"
    if cli/target/release/rtw hub check "$candidate" --base base --actor "$actor" --login "$login" > "$temp/check.log" 2>&1 &&
        cli/target/release/rtw hub build "$candidate" --out "$candidate-dist" >> "$temp/check.log" 2>&1; then
        sed 's/^/rtw: /' "$temp/check.log"
        checked=$(jq -cn --argjson number "$number" --arg head "$head" --arg base "$base_sha" --arg tree "$tree" '{number: $number, head: $head, base: $base, tree: $tree}')
        echo "submission=$checked" >> "$GITHUB_OUTPUT"
        echo "Checked PR #$number at $head against $base_sha."
        exit 0
    fi
    sed 's/^/rtw: /' "$temp/check.log"
    rm -rf "$candidate"
    echo "PR #$number failed validation. It will be checked again."
done < <(jq -c '.[]' <<< "$SUBMISSIONS")
