<p align="center"><img src="docs/hero.png" alt="Tuck: one icon for a crowded Mac menu bar" width="100%"></p>

<p align="center"><strong>Hides the menu bar icons you don't need to see behind a single icon.</strong></p>

<p align="center">
Click it and every tucked icon is listed on its own line. Pick one and it opens as if you had clicked it in the bar.<br>
About 200 lines of Swift, and nothing runs in the background: Tuck only does work when you click its icon.
</p>

<p align="center">
  <a href="https://github.com/isoglu/Tuck/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/isoglu/Tuck?label=release&color=2b4fb8"></a>
  <a href="https://github.com/isoglu/Tuck/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/isoglu/Tuck?style=flat&logo=github&label=stars&color=2b4fb8"></a>
  <a href="https://github.com/isoglu/Tuck/actions/workflows/tests.yml"><img alt="Tests" src="https://github.com/isoglu/Tuck/actions/workflows/tests.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2b4fb8"></a>
  <img alt="macOS 13 or later" src="https://img.shields.io/badge/macOS-13%2B-2b4fb8?logo=apple&logoColor=white">
  <img alt="Written in Swift with AppKit" src="https://img.shields.io/badge/Swift-AppKit-2b4fb8?logo=swift&logoColor=white">
  <a href="https://isoglu.com"><img alt="By Sinan Isoglu" src="https://img.shields.io/badge/by-Sinan%20Isoglu-8aa0ad"></a>
</p>

<p align="center">
  <a href="https://github.com/isoglu/Tuck/releases/latest"><img alt="Download for Mac" src="https://img.shields.io/badge/Download%20for%20Mac-0a84ff?style=for-the-badge&logo=apple&logoColor=white"></a>
</p>

<p align="center"><a href="#install">Install</a> · <a href="#use">Use</a> · <a href="#how-it-works">How it works</a> · <a href="#build-from-source">Build from source</a> · <a href="#limits">Limits</a></p>

<p align="center">
<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/before-after.png">
  <img src="docs/tuck.webp" alt="A menu bar with 20 icons folds into one. A click on it lists the hidden icons, and picking the calendar opens its menu in the bar as always. Then the bar folds again." width="100%">
</picture>
</p>

## Install

1. Download `Tuck-<version>.dmg` from [Releases](https://github.com/isoglu/Tuck/releases/latest), open it and drag Tuck to Applications.
2. Open Tuck. The first time, macOS says it can't check Tuck for malware, because Tuck isn't notarized by Apple. Go to System Settings → Privacy & Security, scroll down and click **Open Anyway**. You only need to do this once.
3. Allow Tuck under System Settings → Privacy & Security → **Accessibility**. Tuck needs this to read, click and move menu bar icons.
4. Optional: in Tuck's menu, choose **Open at Login**.

Tuck needs macOS 13 or later. It has been tested on macOS 26.

## Use

<p align="center"><img src="docs/menu.png" alt="Tuck's menu: every tucked icon on its own line, and the Choose Icons to Tuck submenu with check marks next to the tucked icons" width="100%"></p>

- **Click ≡** to see the tucked icons, one per line. Click a line to open that icon's menu or panel. The bar unfolds while it's open and folds again when you close it.
- **Choose Icons to Tuck** lists every icon in the bar, with a check mark next to the tucked ones. Click an icon to tuck it or bring it back.
- **Show All Icons** unfolds the bar. Hold ⌘ and drag icons yourself: anything left of the small ‹ divider gets tucked. Click ≡ to fold the bar again.

macOS remembers where every icon sits, so your choices survive restarts. Tuck keeps no settings of its own.

## How it works

<p align="center"><img src="docs/how-it-works.png" alt="Tuck's divider is 10,000 points wide, so macOS pushes it and every icon to its left off screen. Click ≡ to list the tucked icons, pick a line to open one, close it and the bar folds again." width="100%"></p>

- **Hiding:** Tuck puts a divider in the menu bar. To fold, it makes the divider 10,000 points wide. That doesn't fit, so macOS hides the divider and every icon to its left. Hidden Bar and Ice use the same trick.
- **Listing:** Tuck reads each app's menu bar icons through the Accessibility API (`AXExtrasMenuBar`).
- **Opening and moving:** Tuck opens an icon with a real mouse click and moves it with a ⌘-drag, exactly what you would do by hand. Some apps ignore Accessibility "press" actions, which is why it uses real clicks.
- **Privacy:** no data is collected. The only network access is the update check against this repository's releases.

## Updates

Tuck updates itself with [Sparkle](https://sparkle-project.org). Once a day it checks the latest GitHub release and, if there is an update, downloads and installs it in the background. The new version runs the next time Tuck starts or the Mac restarts. Every update carries an EdDSA signature, and Tuck refuses any update that fails the check. You can also choose **Check for Updates…** in the menu.

## Build from source

```sh
./build.sh
```

This needs the Xcode Command Line Tools. The script downloads Sparkle 2.10.1 and checks its SHA-256, then builds Tuck, installs it in `~/Applications` and starts it. It signs with a code-signing identity called "Tuck Signing" if your keychain has one (set `TUCK_SIGN` to use another). Otherwise it signs ad hoc, and macOS then asks for the Accessibility permission again after every build.

Self-check: `~/Applications/Tuck.app/Contents/MacOS/Tuck --selftest`

The images in `docs/` are drawn by code: `swift icon.swift docs/icon.png && swift docs/visuals.swift`. The drawn copies come out about twice the size; the committed ones are re-encoded losslessly (Pillow, `optimize=True`), so redo that step after regenerating.

## Release (maintainer)

1. Raise the number in `VERSION` and commit.
2. Run `./release.sh`.

The script builds the DMG, the update zip and `appcast.xml`, signs the zip with the Sparkle key in the keychain, and asks before publishing the GitHub release.

## Limits

- Tuck only reads the menu bar on the main display.
- The list shows each app's icon, not the exact symbol it has in the menu bar. Showing those would need Screen Recording permission.
- If an icon opens a normal app window rather than a menu or panel, the bar stays unfolded until that window closes or you click ≡.
- Opening or moving an icon moves the mouse pointer onto it.
- The clock and Control Center are fixed by macOS and can't be tucked.

## License

MIT. Tuck includes Sparkle, which has its own MIT license (shipped inside the app as `Sparkle LICENSE.txt`).
