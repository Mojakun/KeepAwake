# KeepAwake

**English** | [日本語](docs/readme/README.ja.md) | [简体中文](docs/readme/README.zh-Hans.md) | [繁體中文](docs/readme/README.zh-Hant.md) | [한국어](docs/readme/README.ko.md) | [Español](docs/readme/README.es.md) | [Deutsch](docs/readme/README.de.md) | [Français](docs/readme/README.fr.md) | [Português (Brasil)](docs/readme/README.pt-BR.md) | [Italiano](docs/readme/README.it.md)

A macOS menu bar app that keeps your Mac from going to sleep.

- Click: turn sleep prevention on / off
- Right-click (or Option / Control-click): menu — turn on for a set time, keep on indefinitely, launch at login, check for updates, language, quit

It cannot prevent sleep when you close the lid or put the Mac to sleep yourself (a macOS limitation).

## Download

**[⬇ Download KeepAwake.dmg](https://github.com/Mojakun/KeepAwake/releases/latest/download/KeepAwake.dmg)** (latest version), open it and drag `KeepAwake` onto the `Applications` folder. Release notes: [latest release](https://github.com/Mojakun/KeepAwake/releases/latest).

The app is not notarized by Apple, so macOS blocks it the first time ("Apple could not verify…" on macOS 15 and later, "can't be opened…" on macOS 13 and 14). Close that dialog, then open **System Settings → Privacy & Security** and click **Open Anyway**. The release notes have step-by-step instructions.

### Updates

KeepAwake checks for a new version when it starts and about once a day after that. When there is one, the menu shows **Update Available**; choosing it opens the release page, where you download the new DMG and replace the app. You can also choose **Check for Updates…**, or turn off **Check for Updates Automatically**.

To check, the app asks the GitHub API for this repository's latest release (`api.github.com`). It sends nothing about you or your Mac, but GitHub sees the request's IP address, as with any website.

## Building from source

### Requirements

- macOS 13 or later
- Swift 5.9 or later (the Command Line Tools are enough; running the tests needs Swift 6)

### Build and install

```sh
./scripts/build.sh
```

This installs `~/Applications/KeepAwake.app` and launches it.

### Tests

```sh
swift test
```

GitHub Actions runs the tests on every pull request and on every push to `staging`. On pull requests that GitHub Actions opens itself (Release to main, Sync main into staging), those runs may wait for approval; the Release to main pull request already has its required checks from the runs for pushes to `staging`. See [RELEASE.md](RELEASE.md).

## Branches and releases

- Work happens on branches cut from `staging` (`feature/xxx`, `fix/xxx`, ...), merged into `staging` through pull requests
- Whenever `staging` changes and has file changes against `main`, a `staging` → `main` pull request called "Release to main" is opened automatically
- Releasing means merging that pull request: it creates the `v<version>` tag and a GitHub Release with the DMG, and opens a pull request that syncs `main` back into `staging`

See [RELEASE.md](RELEASE.md) for the full steps.

## Project layout

| Path | Role |
|---|---|
| `Sources/KeepAwakeCore` | State, deadlines and the access to all user-facing text (`Strings.swift`); no OS dependencies |
| `Sources/KeepAwakeSystem` | Wrappers around macOS features (IOKit, timers, login items) |
| `Sources/KeepAwakeUI` | The menu bar item and its menu |
| `Sources/KeepAwake` | App entry point that wires everything together |
| `Resources/Info.plist` | App metadata |
| `Resources/<language>.lproj` | The app's text in each language |
| `scripts/build.sh` | Builds the .app and installs it |
| `scripts/check-version.sh` | Checks that the version in Info.plist can be released |
| `scripts/package.sh` | Builds the universal release DMG (used by GitHub Actions); needs Python 3.11+ and macOS 14+ |
| `scripts/icon/` | Draws the app icon (a white cup) at every size and puts it into the app as `AppIcon.icns` (`build-icns.sh`, used by both build scripts) |
| `scripts/dmg/` | The DMG window: layout (`settings.py`), background with the arrow (`make-background.swift`), and dmgbuild with its pinned wheels |
| `docs/readme` | Translations of this README |

## Localization

The app follows the language set in macOS, or the one chosen under **Language** in its menu (it restarts to switch). Choosing **Same as System** goes back to following macOS. Its text lives in `Resources/<language>.lproj/Localizable.strings`; English (`Resources/en.lproj`) is the source, and anything not translated falls back to it. The code reads the text only through `Sources/KeepAwakeCore/Strings.swift`, where each entry is a complete phrase with placeholders.

To add a language, copy `Resources/en.lproj` to `Resources/<language>.lproj` and translate the values. `swift test` checks that every translation has the same keys and placeholders as English. Also add the install steps in that language to `.github/release-header.md` (a `<details>` section and the list at the top), which `swift test` checks too. Debug builds without an app bundle (`swift run`, the tests) are always in English, read from `Resources/en.lproj`. Build the app with `scripts/build.sh` to see it in other languages.

## Translations of this README

`docs/readme/README.<language>.md` translate the parts of this README for people using the app (what it does, download, updates); building and releasing stay in English. When those parts change here, update every translation in the same pull request. `swift test` checks that each README links to all the others and that their links work.

## License

MIT
