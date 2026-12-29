#!/usr/bin/env bash
# Read bounded object names from an index envelope. The CLI authenticates the prior index.
set -euo pipefail
(( $(wc -c < "$1") <= 120 * 1024 ))
jq -ers --argjson sequence "$2" '
    if length != 1 then error("expected one index") else .[0].manifest | @base64d | fromjson end
    | if .format == 1 and .source == "rtw-hub" and .channel == "main" and .sequence == $sequence
        and (.count | type == "number" and . == floor and . >= 1 and . <= 10000)
        and (.pages | type == "array" and length >= 1) and (.pages | length) <= .count
        and all(.pages[];
            (.digest | test("\\Asha256:[0-9a-f]{64}\\z"))
            and .file == (.digest[7:] + ".json")
            and (.bytes | type == "number" and . == floor and . >= 1 and . <= 122880))
        and ([.pages[].bytes] | add) <= 8388608
        and (.pages | length) == ([.pages[].file] | unique | length)
      then .pages[] | [.file, .digest, .bytes] | @tsv
      else error("invalid index page references")
      end
' "$1"
