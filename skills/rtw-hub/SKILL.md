---
name: rtw-hub
description: Create, review or update an RTW Hub listing with the rtw CLI. Use for color themes, packaged extensions, World templates and custom RTW content submitted through GitHub.
---

Read the catalog README and the nearest existing listing of the same type. Use the CLI revision pinned in the catalog workflow. Keep the task local unless the author explicitly requests submission.

1. Confirm the lowercase publisher and stable slug. For a first contribution, use `rtw hub claim` with the intended authenticated GitHub account. Never change an existing numeric owner.
2. For a new theme, run `rtw hub new publisher/slug`. For prebuilt content add `--from path/to/file.rtw`. For an update edit the original directory. Verify the digest when replacing a prebuilt archive. Never run submitted scripts to inspect a package.
3. Check `rtw.toml` for the real type. For themes allow only palette hex colors and a light or dark mode. For extensions compare the packaged ID, version, components, runtime and secret requests, native entries and platform with the prior version. Flag every escalation for review. Preserve the author's chosen license.
4. Describe observable changes. Use real screenshots from a disposable profile with synthetic content. For a background component identify the consuming view in the listing. Never expose credentials, local paths or personal Worlds.
5. Run `rtw hub check items/publisher/slug`, then `rtw hub preview items/publisher/slug --out <fresh-path>.html`. Inspect the rendered result. Run `rtw hub check` at the root, then `rtw hub submit items/publisher/slug` to review the proposal locally.
6. Check that the branch contains only this listing and any first publisher claim. With explicit submission approval, use `--publish` once after committing. If the push succeeds but PR creation fails, inspect the remote branch and existing PRs before retrying.
