<p align="center">
  <img src="assets/logo.svg" alt="macshot logo" width="160">
</p>

<h1 align="center">macshot</h1>

<p align="center">A private screenshot and annotation tool for macOS.</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#features">Features</a> ·
  <a href="#keyboard">Keyboard</a> ·
  <a href="#privacy">Privacy</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/editor-dark.png">
    <img src="docs/images/editor-light.png" width="800" alt="The macshot editor with a sample capture: a red rectangle around a heading, numbered badges, a solid redaction over an email address, and an arrow from the text “Up 24%” to the tallest bar of a chart.">
  </picture>
</p>

macshot freezes the screen, lets you select an area, window or display, and gives you annotation tools before you copy, save or pin the result. This fork of [sw33tLie/macshot](https://github.com/sw33tLie/macshot) keeps the screenshot tool and removes everything that records or uploads.

## Install

Requires macOS 27.3 or later on Apple silicon. To build from source, use the Xcode 27.3 Command Line Tools or Xcode 27.3 or later, with Swift 6.4 or later and a macOS 27.3 SDK.

```fish
git clone https://github.com/pgilad/macshot.git
cd macshot
scripts/create-signing-identity.sh /path/to/gilad-peleg-local-signing.p12
make install            # build, sign, copy to /Applications and start
```

Import the shared `Gilad Peleg Local Signing` identity from your 1Password backup on each build Mac. Keychain asks for the backup password. `make signing-identity` checks that the identity is valid; it does not create another key. Reusing the identity keeps the app's signing identity stable across rebuilds. On first start, grant **Screen Recording** (in System Settings: **Screen & System Audio Recording**). Scroll capture's auto-scroll and element snapping also ask for **System & App Protection Override**. If you allow only some apps, both work only in those apps.

Local builds require this identity by default. To use another identity, set `MACSHOT_SIGN_IDENTITY`. For an ad-hoc build, run `env MACSHOT_SIGN_IDENTITY=- make app`; CI uses this option explicitly.

The bundle ID is now `com.giladpeleg.macshot`. Data and settings from the former `com.pgilad.macshot` sandbox remain in that container and are not migrated automatically. Grant the permissions to the new app after installation.

To update, run `git pull` and `make install`. **Check for Updates…** in the menu bar menu tells you when a new release is out.

### Download

A `v*` tag publishes a signed arm64 build on the [Releases](https://github.com/pgilad/macshot/releases) page, with a SHA-256 file and a build provenance attestation. The app is not notarized: on first start, macOS blocks it, and you must click **Open Anyway** in **System Settings → Privacy & Security**. To update, replace the app with a newer release. **Check for Updates…** in the menu bar menu tells you when a new release is out.

Releases use the same `Gilad Peleg Local Signing` identity as local builds. To set up the repository's release secrets, run `scripts/configure-release-signing.sh /path/to/gilad-peleg-local-signing.p12` with the shared backup. The script asks for its password; it does not create a certificate.

## Features

- Capture an area, a window (with transparent corners), a full display or the last area again. Selections can span displays.
- Freeze transient UI: menus and Spotlight-style panels stay in the capture.
- Annotate with arrows, lines, shapes, text, pencil, marker, numbered steps, emoji stamps, a pixel ruler, a magnifier and a spotlight. Click any annotation to move, resize, rotate or restyle it.
- Redact with pixelate, blur, solid fill or erase, or let auto-redact find emails, phone numbers, card numbers and API keys.
- Read text and QR codes with on-device OCR.
- Scroll capture stitches a long page into one image.
- Beautify with a window frame, shadow and gradient backdrop, or adjust brightness, contrast and color.
- Remove the background of a subject, and invert colors.
- Pin a capture as a floating window, or keep it in the floating thumbnail.
- Open a capture in the editor window to crop, flip, zoom, add more captures or paste images.
- Browse recent captures and reopen them with their annotations still editable.
- Save as PNG, JPEG, HEIC or AVIF, with filename templates and subfolders.

## Keyboard

Global shortcuts (change or add more in **Settings → Shortcuts**):

| Key | Action |
| --- | --- |
| <kbd>⇧⌘X</kbd> | Capture an area |

Full screen, OCR, quick capture, scroll capture, history and pin from clipboard have no default shortcut, so macshot does not take common app shortcuts such as <kbd>⇧⌘T</kbd> or <kbd>⇧⌘S</kbd>.

During a capture:

| Key | Action |
| --- | --- |
| <kbd>↩</kbd> | Confirm (copy or save, as set in Settings) |
| <kbd>⌘C</kbd> / <kbd>⌘S</kbd> | Copy / save |
| <kbd>⌘Z</kbd> / <kbd>⇧⌘Z</kbd> | Undo / redo |
| <kbd>⇥</kbd> | Turn window snapping on or off |
| <kbd>F</kbd> before you select | Select the full screen |
| <kbd>⇧</kbd> while drawing | Straight lines and regular shapes |
| <kbd>Space</kbd> while drawing | Move the shape |
| <kbd>⌫</kbd> | Delete the selected annotation |
| <kbd>⎋</kbd> | Cancel |

Tools have single-key shortcuts after you select an area: <kbd>A</kbd> arrow, <kbd>L</kbd> line, <kbd>P</kbd> pencil, <kbd>M</kbd> marker, <kbd>R</kbd> rectangle, <kbd>O</kbd> ellipse, <kbd>T</kbd> text, <kbd>N</kbd> number, <kbd>B</kbd> censor, <kbd>H</kbd> spotlight, <kbd>I</kbd> color sampler, <kbd>G</kbd> stamp, <kbd>S</kbd> auto-adjust the selection, <kbd>E</kbd> open in the editor, <kbd>F</kbd> pin. Change them in **Settings → Shortcuts**.

## Privacy

- No telemetry, no auto-updater and no upload. The only network request is the update check: once a day, and when you choose **Check for Updates…**, macshot asks the GitHub API for the latest release. It sends nothing about you or your captures. To turn off the daily check, go to **Settings → About**.
- OCR, QR reading, auto-redact and background removal run on this Mac with Apple's Vision framework.
- The app links only Apple frameworks.
- Captures stay in the app container and the save folder you choose. History keeps the 10 most recent captures by default. A capture with redactions is kept only flattened, so the redacted pixels cannot be recovered from history.
- The `macshot://` URL scheme is off by default. When on, it can only start an interactive capture or open Settings.

See [PRIVACY.md](PRIVACY.md) for the details.

## About this fork

This fork started from macshot 4.4.0-beta.6 by sw33tLie. It removes screen recording and the video editor, uploads to imgbb, Google Drive and S3, OCR translation, Sparkle auto-update, rich-text clipboard pins, WebP saving, translations of the app, and all third-party Swift packages. It builds with SwiftPM. Its bundle ID is `com.giladpeleg.macshot`, so it does not share data or permissions with upstream macshot.

## Development

```fish
make test            # unit tests (Swift Testing)
make self-test       # the editor, Settings and saving in real windows (debug build)
make lint            # SwiftLint (brew install swiftlint)
make perf            # scroll capture stitching timings (release build)
make readme-images   # render the README screenshots
make app             # release build in build/macshot.app
make run             # build and start build/macshot.app
```

The tests run headless: they need no Screen Recording permission and no windows. None of these targets captures the screen.

## License

GPLv3. See [LICENSE](LICENSE).
