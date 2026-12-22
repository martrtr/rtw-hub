# RTW Hub

Community content for [Rintawa](https://github.com/martrtr/rintawa). This repository holds the catalog sources. The [rtw command](https://github.com/martrtr/rtw-cli) builds the catalog used by clients.

| [Afterglow](items/martrtr/afterglow) | [Sea Glass](items/martrtr/sea-glass) |
| --- | --- |
| ![Dark plum panels with apricot controls in Packages](items/martrtr/afterglow/preview.webp) | ![Pale mint panels with teal controls in Packages](items/martrtr/sea-glass/preview.webp) |
| Dark · [Palette](items/martrtr/afterglow/package/theme.json) | Light · [Palette](items/martrtr/sea-glass/package/theme.json) |

[Latest signed index](https://github.com/martrtr/rtw-hub/releases/latest/download/index.json) · [Download files](https://github.com/martrtr/rtw-hub/releases/tag/objects) · [Author skill](skills/rtw-hub/SKILL.md)

The previews show the palettes in a test installation. Installing a theme requires a compatible appearance provider. An RTW import alone does not activate it.

## rtwKit

[Browse the listings](items/martrtr) for all 19 extensions and the Text Roleplay World template from [rtwKit dev cdd3f64](https://github.com/martrtr/rtwKit/tree/cdd3f648eb0bcf07324fd1d8dd19aeb6a629bf35). Each RTW is byte-for-byte the corresponding file from the signed recommended desktop kit. The browser shell has separate Linux and Windows builds.

Update Rintawa Core first. These builds use the [WebSocket and permission APIs in dev](https://github.com/martrtr/rintawa/tree/a52207b1919744ef8eb5f7b31d6004cece572acc). Open **Packages → Hub** to browse screenshots and download a package. Select **Install** to review access for the chosen target.

![RTW Hub in Packages](items/martrtr/package-manager/full-grid.png)

For a new installation, choose the recommended kit in the installer. To start a story, select **Text Roleplay → Create World** and review the requested access. A standalone extension that needs background work at startup can fail to start without a prior grant. Use the recommended kit or the template for first-time setup.

Hub statistics are on by default. Downloads and likes can be linked to one public pseudonym. To keep them private, turn off sharing in **Settings → Package Manager → RTW Hub** before downloading.

## Contribute

New to Git? [Propose a theme](https://github.com/martrtr/rtw-hub/issues/new?template=theme.yml). Paste the colors and attach a screenshot. A maintainer can prepare the listing for review. Use only assets you have permission to publish.

For a pull request, fork this repository, clone your fork and create a topic branch. Download [rtw 0.1.1](https://github.com/martrtr/rtw-cli/releases/tag/v0.1.1) or install the same CLI as CI with Rust 1.98 or later.

```sh
cargo install --locked --git https://github.com/martrtr/rtw-cli --rev fd4d88c38697d66d75404c11dd3431908e89c5c2 rtw-cli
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

Only the final command pushes your branch and opens a pull request. You can also open it yourself on GitHub. Submit one listing per PR. Catalog checks open submissions from `main` every five minutes. It automatically merges a checked submission and publishes the signed catalog. The next run rechecks submissions that changed and retries pending publication. Existing publishers keep their numeric account IDs after a username change. Ownership transfers, withdrawals and changes to the catalog itself need separate maintainer review. No package scripts run during catalog checks.

## Listing format

A listing's ID is its path relative to `items/`, e.g. `martrtr/afterglow`. Use lowercase letters, digits and hyphens. Start with a letter or digit. Each segment can contain up to 64 characters.

* `hub.json` uses `format` 1. Include a display name, semantic version, summary, license, tags, changes and an ordered list of preview filenames. See [a complete example](items/martrtr/afterglow/hub.json).
* Choose one package source. A local directory uses `{"directory":"package"}`. A prebuilt file uses `{"file":"package.rtw","digest":"sha256:…"}` with 64 lowercase hexadecimal digits. Both are relative to the listing. Keep prebuilt files under GitHub's regular Git file limit.
* Each RTW has one content type from `rtw.toml`. Custom content is allowed. Only the matching format owner can interpret it. A World template is a template, never an active World. The catalog provides no runtime grants.
* Set `platform` to a Rintawa platform ID such as `linux-x86_64` for platform builds. Portable content defaults to `any`.
* Include up to eight PNG or WebP screenshots beside `hub.json`, at most 4 MiB each and 3840 pixels per edge. Remove personal data before sharing. For background providers, describe the consuming workflow shown.
* When package bytes change, update `changes`. The digest distinguishes rebuilds with the same version. Preserve the publisher, path, content type, platform and extension ID.

### Color themes

A `rintawa.ui.theme@1` package contains exactly `rtw.toml` and `theme.json`. The theme specifies `mode` (`light` or `dark`) and a `palette` of semantic colors in `#RRGGBB` or `#RRGGBBAA` notation. Use keys supported by the intended appearance provider. Test normal, muted, selected and accent text on their actual backgrounds. No CSS, scripts or external URLs are accepted as colors.

## Build and verify

```sh
rtw hub build --out dist
rtw hub preview --out gallery.html
```

The local index is unsigned. Production publishes immutable objects by SHA-256 before releasing the signed root. Download the latest `index.json` and referenced files into one directory. Pin the [public key](hub.pub) through an independent trusted channel first.

```sh
rtw hub verify snapshot --key hub.pub --source rtw-hub --channel main --minimum 1
```

Clients verify Ed25519 over the decoded bytes of the Base64 `manifest` before reading JSON. Check source, channel and sequence against the highest previously accepted sequence. Each page and asset has a digest, size in bytes and filename. Resolve filenames relative to `https://github.com/martrtr/rtw-hub/releases/download/objects/`. Recheck every file, including previews, before use. A valid signature authenticates the catalog. Review permissions and native code separately.

Content licenses are specified per item. Credit the publisher and link to the listing when using the example themes.
