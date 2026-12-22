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
    if ! git -C base fetch --no-tags origin "refs/pull/$number/merge"; then
        echo "PR #$number has no available merge ref. It will be checked again."
        continue
    fi
    merge=$(git -C base rev-parse FETCH_HEAD)
    if [[ $(git -C base show -s --format=%P "$merge") != "$base_sha $head" ]]; then
        echo "PR #$number or main changed. It will be checked again."
        continue
    fi
    if ! check_scope "$merge"; then
        echo "PR #$number must only change one listing and its publisher registration."
        continue
    fi

    # Check the synthetic merge tree as data using the pinned CLI from outside that tree.
    git -C base worktree add --quiet --detach "$candidate" "$merge"
    if cli/target/release/rtw hub check "$candidate" --base base --actor "$actor" --login "$login" > "$temp/check.log" 2>&1 &&
        cli/target/release/rtw hub build "$candidate" --out "$candidate-dist" >> "$temp/check.log" 2>&1; then
        sed 's/^/rtw: /' "$temp/check.log"
        checked=$(jq -cn --argjson number "$number" --arg head "$head" --arg base "$base_sha" '{number: $number, head: $head, base: $base}')
        echo "submission=$checked" >> "$GITHUB_OUTPUT"
        echo "Checked PR #$number at $head against $base_sha."
        exit 0
    fi
    sed 's/^/rtw: /' "$temp/check.log"
    git -C base worktree remove --force "$candidate"
    echo "PR #$number failed validation. It will be checked again."
done < <(jq -c '.[]' <<< "$SUBMISSIONS")
