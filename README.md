# Editroom Relay

<p align="center"><img src="docs/relay-icon.png" width="128" alt="Editroom Relay ZXQ icon"></p>

A personal fork of [robbietilton/Editroom](https://github.com/robbietilton/Editroom), adding support for the existing Codex provider configuration managed by CC Switch.

**[下载 macOS 安装包 / Download DMG](https://github.com/Elij-0402/Editroom/releases/latest/download/Editroom-Relay-macOS-arm64.dmg)** · [ZIP](https://github.com/Elij-0402/Editroom/releases/latest/download/Editroom-Relay-macOS-arm64.zip) · [Release notes / All versions](https://github.com/Elij-0402/Editroom/releases)

For Apple silicon Macs running macOS 14 or later. Community build, ad-hoc signed and not Apple-notarized.

## Use your configured provider

1. Install the standalone Codex CLI and configure its provider in CC Switch. The provider must support the Responses API and tool calls; visual editing also needs image input.
2. Open **Magic → Codex → CC Switch / Codex config**. No official account login is requested in this mode.
3. Check the provider name, choose a model and enter your editing request. After switching providers in CC Switch, click **Refresh** or reopen Magic.

The app reads `$CODEX_HOME/config.toml` (normally `~/.codex/config.toml`) and its `model_catalog_json`. It supports inline provider credentials, API keys in `auth.json`, and environment credentials available to the app. It does not read CC Switch's database, copy your settings into the repository, or change the original Codex configuration. Named Codex profiles and keychain-only provider credentials are currently not imported.

Each run gets a private temporary configuration containing the selected provider and Editroom tools only. Other MCP servers, hooks and personal instructions are not imported. The temporary configuration is removed when the run ends. Provider usage is billed by your provider. Claude and the official Codex mode retain the upstream authentication flow.

## Downloads and builds

[Downloads](https://github.com/Elij-0402/Editroom/releases/latest) are published in this fork's Releases, with the newest release marked **Latest**. **Editroom Relay.app** uses the black-and-gold ZXQ icon, a separate bundle identifier, recovery/cache folders and MCP port (47921), and can coexist with the original app. Upstream automatic updates are disabled; **Check for Updates** opens this fork's releases.

GitHub Actions builds an Apple silicon DMG and ZIP on pushes to `main`. A `relay-v*` tag publishes a release after tests and compilation pass. Builds are ad-hoc signed, **not Apple-notarized**; macOS may require approval in **System Settings → Privacy & Security**. Developer ID signing and notarization are needed for a normal trusted distribution. Real-footage editing still needs broader validation, and provider compatibility varies.

Relay builds with Xcode 26. Apple's optional macOS 27 on-device image-description path is disabled for SDK compatibility; Vision tagging and remote model image tools remain available.

Local build (full Xcode 26+ required):

```sh
swift test
bash scripts/build-relay.sh
```

Output: `dist/Editroom-Relay-macOS-arm64.dmg` and `.zip`. The original `scripts/release.sh` / `publish.sh` are upstream references; use `build-relay.sh` and the workflow for this fork.

The Relay icon uses user-supplied artwork in `docs/relay-icon-artwork.png`. Regenerate the asset catalog with `zsh scripts/make-icon.sh docs/relay-icon-artwork.png`.

The original MIT notice and bundled FFmpeg/Sparkle notices remain applicable. TOMLKit is MIT licensed and includes toml++ (MIT).

---

# Editing features inherited from Editroom

Fast and powerful video editing for Mac. Free, open source, and always yours.

Editroom has the pro editing tools you need — color grading, speed ramps, transitions, audio mixing, loudness targets and exports in any shape — in a 7.5 MB app that plays 4K in realtime, with no proxies or buffering. Say what you want and watch Claude, ChatGPT or your Mac cut it for you.

Because it's open source, you can download the Xcode project and add, remove, or modify any feature to fit your workflow.

![Editroom](docs/screenshot.webp)

## Installation

Download the latest Relay release from [GitHub Releases](https://github.com/Elij-0402/Editroom/releases/latest), open the DMG and drag **Editroom Relay** to Applications. **Check for Updates…** opens this fork's downloads.

## Features

### Editing
- Sharp from edit to export in 4K, in realtime: no lag, buffering, or proxies
- Opens any format: iPhone, Canon, Sony, Nikon and Fuji footage, and files macOS can't open itself (MXF, MKV, WebM…)
- Markers and in/out points, to mark the moments that matter and work on or export just part of your edit
- Split, ripple delete, close gaps, detach audio, duplicate, freeze frame and reverse
- Text and solids, on as many video and audio tracks as you need
- Editable keyboard shortcuts

### Color
- Color grading: load your own LUTs or pick a look, then fine-tune exposure, contrast, white balance and saturation
- Copy a grade from one clip and paste it onto others

### Speed and transitions
- Speed ramps: slow down part of a clip, then ease back to normal speed
- Dissolve, dip to black or wipe between clips
- Fade picture and sound in and out, with a choice of curves

### Audio
- Cut to the beat: cuts land on the beat of your music automatically
- Solo, mute and set levels per track, with meters and waveforms
- Even out audio levels across clips

### Export
- Loudness targets: export at the right level for YouTube, podcasts or broadcast (-14 LUFS and others), no audio know-how needed
- Export any shape: turn one edit into vertical, square or portrait, and choose what stays in frame

### Find any moment
- Search for what's in a clip: people, places and things (beach, car, night, laughing, dog…)
- Every clip is transcribed, so you can search what was said

### Magic
Say what you want, and watch it get cut. Type a request like *"Make an intro montage from the best moments. Cut to the beat. Slow-mo on @birthday-party when cake is thrown"* and pick who does the work:

- **Claude** — uses your Claude plan, through the Claude app
- **ChatGPT** — uses your ChatGPT plan, through ChatGPT or Codex
- **Local** — runs entirely on your Mac with Apple's on-device model, with nothing sent anywhere

Mention a clip with `@` or point at the playhead with `@playhead`. Every Magic edit can be undone.

### Works with AI agents
- Claude and ChatGPT can edit an open project directly over MCP, with their own cursor on the timeline. Connect them in Settings › Magic; no API keys needed.

## Requirements

- macOS 14 or later on a Mac with Apple silicon
- Magic's Local option needs Apple Intelligence (macOS 26 or later)
- Magic's Claude and ChatGPT options need the Claude app, or ChatGPT / Codex, signed in to your plan
- Xcode 26 or later (to build from source)

## Building

Open `Editroom.xcodeproj` and run the **Editroom** scheme.

## Releasing

`scripts/release.sh` builds a Release version, signs it with Developer ID, notarizes and staples it, and packages it into `dist/Editroom-<version>.dmg`. `scripts/publish.sh` then creates the GitHub Release and updates the Sparkle feed (`appcast.xml`).

They need, all kept outside this repository:

- a **Developer ID Application** certificate in the login keychain
- notarization credentials saved with `xcrun notarytool store-credentials "editroom-notary" …`
- the Sparkle signing key in the login keychain (`generate_keys --account editroom`)
- [`create-dmg`](https://github.com/create-dmg/create-dmg) (`brew install create-dmg`) and [`gh`](https://cli.github.com)

## License

MIT — see [LICENSE](LICENSE).

Editroom includes [FFmpeg](https://ffmpeg.org) 9.1, licensed under the GNU LGPL 2.1 or later, which it runs as a separate program to open formats macOS can't. See [Vendor/ffmpeg](Vendor/ffmpeg/README.md) for its source and build options. Updates are handled by [Sparkle](https://sparkle-project.org) (MIT).
