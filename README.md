# RTW Hub

Community content for [Rintawa](https://github.com/martrtr/rintawa). This repository holds the catalog sources. The [rtw command](https://github.com/martrtr/rtw-cli) builds the catalog used by clients.

[Latest signed index](https://github.com/martrtr/rtw-hub/releases/latest/download/index.json) · [Download files](https://github.com/martrtr/rtw-hub/releases/tag/objects) · [Author skill](skills/rtw-hub/SKILL.md)

## rtwKit

[Browse the listings](items/martrtr) for 20 extensions and the Text Roleplay World template from [rtwKit dev 032506b](https://github.com/martrtr/rtwKit/tree/032506bcffb5d3e3ad04d87cfb575f7978671c49). Each RTW matches the corresponding file in the signed recommended desktop kit. Web UI has separate Linux and Windows builds.

Update Rintawa Core first. This kit was built with [Core dev 3190d11](https://github.com/martrtr/rintawa/tree/3190d11e95bbc171c49cc22c75a557fbd9cfe1a4). Open **Hub** to browse screenshots and download a package. Choose **Install** to review dependencies and access for General or a World. For example, when you add [Psychology](items/martrtr/memory), Packages can suggest providers for missing contracts from your library and Hub.

![RTW Hub in Packages](items/martrtr/package-manager/full-grid.png)

For a new installation, choose the recommended kit in the installer. To start a story, select **Text Roleplay → Create World** and review the requested access. A standalone extension that needs background work at startup can fail to start without a prior grant. Use the recommended kit or the template for first-time setup.

Hub statistics are on by default. Downloads and likes can be linked to one public pseudonym. To keep them private, turn off sharing in **Settings → Package Manager → RTW Hub** before downloading.

## Contribute

New to Git? [Propose a theme](https://github.com/martrtr/rtw-hub/issues/new?template=theme.yml). Paste the colors and attach a screenshot. A maintainer can prepare the listing for review. Use only assets you have permission to publish.

For a pull request, fork this repository, clone your fork and create a topic branch. Install the same CLI as CI with Rust 1.98 or later.

```sh
cargo install --locked --git https://github.com/martrtr/rtw-cli --rev ac6fc3201fcc5fe9d4c254eada34118bd306d27f rtw-cli
```

Sign in with GitHub CLI. Register your publisher once with `rtw hub claim`. Use the lowercase publisher printed by that command in place of `luna`.

```sh
rtw hub claim
rtw hub new luna/twilight
rtw hub check items/luna/twilight
rtw hub preview items/luna/twilight
```

Edit the palette and listing, then open the offline `preview.html` in a browser. To create another preview use `--out` with a fresh file name. Review the release notes, license, screenshot and permission requests.

Already have an RTW? Use `rtw hub new luna/twilight --from /path/to/package.rtw` instead of the theme starter. Fill in the empty summary and license. Set the platform when needed. Use a separate slug for each platform-specific build. The tool pins the exact bytes and reads the extension identity from the archive.

```sh
rtw hub check
rtw hub submit items/luna/twilight
git add catalog.json items/luna/twilight
git commit -m "Add Twilight"
rtw hub submit items/luna/twilight --publish
```

Only the final command pushes your branch and opens a pull request. You can also open it yourself on GitHub. Submit one listing per PR. Catalog wakes when a ready PR targeting `main` is opened, updated, reopened or marked ready. It checks open submissions in order, merges one validated submission at a time, and publishes the signed catalog. Scheduled and manual runs also check the queue and retry pending publication. Existing publishers keep their numeric account IDs after a username change. Ownership transfers, withdrawals and changes to the catalog itself need separate maintainer review. No package scripts run during catalog checks.

## Listing format

A listing's ID is its path relative to `items/`, e.g. `martrtr/text-roleplay`. Use lowercase letters, digits and hyphens. Start with a letter or digit. Each segment can contain up to 64 characters.

* `hub.json` uses `format` 1. Include a display name, semantic version, summary, license, tags, changes and an ordered list of preview filenames. See [a complete example](items/martrtr/text-roleplay/hub.json).
* Choose one package source. A local directory uses `{"directory":"package"}`. A prebuilt file uses `{"file":"package.rtw","digest":"sha256:…"}` with 64 lowercase hexadecimal digits. Both are relative to the listing. Keep prebuilt files under GitHub's regular Git file limit.
* Each RTW has one content type from `rtw.toml`. Custom content is allowed. Only the matching format owner can interpret it. A World template is a template, never an active World. The catalog provides no runtime grants.
* Set `platform` to a Rintawa platform ID such as `linux-x86_64` for platform builds. Portable content defaults to `any`.
* The Hub uses the RTW icon from `package-presentation.json` by default. To override the listing avatar, add `"avatar": "avatar.webp"` to `hub.json`. Use PNG, WebP, GIF or JPEG up to 256 KiB and 1024 pixels per edge.
* List up to eight screenshots or short clips in order, e.g. `"previews": ["overview.webp", "demo.webm"]`. Put all media beside `hub.json`. PNG, WebP, GIF and JPEG images can be up to 4 MiB and 3840 pixels per edge. MP4 and WebM clips can be up to 8 MiB each. For MP4, H.264 in 4:2:0 is a good option for browser playback. Check playback in the offline gallery. Remove personal data before sharing. For background providers, describe the consuming workflow shown.
* When package bytes change, update `changes`. The digest distinguishes rebuilds with the same version. Preserve the publisher, path, content type, platform and extension ID.

### Sharing a World setup

Use a World template to share a working set of extensions. Start with a clean
World, configure the intended extensions, stop it and choose **Export World**.
The archive includes saved World data. Review it for private content and
check redistribution rights for every included package and asset.

Try importing the exported RTW in a separate Rintawa Home. Check that the
required General builds are available, review the permission requests, and
start the new World. Describe any additional setup in the listing. Then use
`rtw hub new publisher/name --from /path/to/world.rtw` and follow the normal
submission steps above. A catalog listing cannot grant access on the user's
machine.

### Color themes

A `rintawa.ui.theme@1` package contains exactly `rtw.toml` and `theme.json`. The theme specifies `mode` (`light` or `dark`) and a `palette` of semantic colors in `#RRGGBB` or `#RRGGBBAA` notation. Use keys supported by the intended appearance provider. Test normal, muted, selected and accent text on their actual backgrounds. No CSS, scripts or external URLs are accepted as colors.

## Build and verify

```sh
rtw hub build --out dist
rtw hub preview --out gallery.html
```

The signed catalog can retain up to five earlier builds of a listing, newest first. Publication derives history from the previous published snapshot when the listing, package identity and publisher's numeric account ID are unchanged. Earlier builds can be downloaded manually, including rebuilds with the same version. Authors submit only the current build.

For extensions, `history[].contracts` records the declaration from the signed catalog for that exact build. Publication can omit older declarations to fit catalog size limits. A missing declaration means the dependencies are unknown. An empty declaration means the author listed no required contracts.

For World templates, the CLI derives the optional `worldExtensions` list from enabled components in the current archive. Each entry pairs an extension manifest ID (`subject`) with an embedded build (`digest`). The catalog counts each build once and excludes disabled slots, unused archives and Host prerequisites. If the full set cannot be identified or does not fit, the list is absent. An empty list means there are no enabled extensions. Do not add this field to `hub.json`.

Maintainers can withdraw exact digests in the optional top-level `"withdrawn": ["sha256:…"]` array in `catalog.json`. A withdrawn digest cannot be current and is removed from history. Removing a listing ends its history. Withdrawals remove authorization from the new catalog and leave stored archives and existing installations in place.

The local index is unsigned. Production publishes immutable objects by SHA-256 before releasing the signed root. Download the latest `index.json` and referenced files into one directory. Pin the [public key](hub.pub) through an independent trusted channel first. Use the [CLI revision pinned by Catalog](.github/workflows/catalog.yml) or later to verify snapshots containing earlier builds.

```sh
rtw hub verify snapshot --key hub.pub --source rtw-hub --channel main --minimum 1
```

Clients verify Ed25519 over the decoded bytes of the Base64 `manifest` before reading JSON. Check source, channel and sequence against the highest previously accepted sequence. Each page and asset has a digest, size in bytes and filename. Resolve filenames relative to `https://github.com/martrtr/rtw-hub/releases/download/objects/`. Recheck every file, including previews, before use. A valid signature authenticates the catalog. Review permissions and native code separately.

Content licenses are specified per item. Credit the publisher and link to the original listing.
