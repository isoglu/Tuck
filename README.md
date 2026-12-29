<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/hero-night.svg"><img src="docs/hero.svg" alt="Blue jeans. The icons of a crowded menu bar are pins on the waistband. They jump into the pocket until only Tuck's own icon is left. A click on it, and the list comes out of the pocket." width="100%"></picture>
</p>

<p align="center"><strong>Hides the menu bar icons you don't need to see behind a single icon.</strong></p>

<p align="center">
Click it and every tucked icon is listed on its own line. Pick one and it opens as if you had clicked it in the bar.<br>
About 200 lines of Swift, and nothing runs in the background: Tuck only does work when you click its icon.
</p>

<p align="center">
  <a href="https://github.com/isoglu/Tuck/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/isoglu/Tuck?label=release&color=2b4fb8"></a>
  <a href="https://github.com/isoglu/Tuck"><img alt="GitHub stars" src="https://img.shields.io/github/stars/isoglu/Tuck?style=flat&logo=github&label=stars&color=2b4fb8"></a>
  <a href="https://github.com/isoglu/Tuck/actions/workflows/tests.yml"><img alt="Tests" src="https://github.com/isoglu/Tuck/actions/workflows/tests.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2b4fb8"></a>
  <img alt="macOS 13 or later" src="https://img.shields.io/badge/macOS-13%2B-2b4fb8?logo=apple&logoColor=white">
  <img alt="Written in Swift with AppKit" src="https://img.shields.io/badge/Swift-AppKit-2b4fb8?logo=swift&logoColor=white">
  <a href="https://isoglu.com"><img alt="By Sinan Isoglu" src="https://img.shields.io/badge/by-Sinan%20Isoglu-8aa0ad"></a>
</p>

<p align="center">
  <a href="https://github.com/isoglu/Tuck/releases/latest"><img alt="Download for Mac" src="https://img.shields.io/badge/Download%20for%20Mac-0a84ff?style=for-the-badge&logo=apple&logoColor=white"></a>
</p>

<p align="center"><a href="#what-it-does">What it does</a> · <a href="#install">Install</a> · <a href="#use">Use</a> · <a href="#how-it-works">How it works</a> · <a href="#build-from-source">Build from source</a> · <a href="#limits">Limits</a></p>

<p align="center">
<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/before-after.png">
  <img src="docs/tuck.webp" alt="A menu bar with 20 icons folds into one. A click on it lists the hidden icons, and picking the calendar opens its menu in the bar as always. Then the bar folds again." width="100%">
</picture>
</p>

## What it does

<table>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/pick-night.svg"><img src="docs/pick.svg" alt="A list comes out of a jeans pocket. Calendar is picked, its pin jumps back to the bar and opens its month" width="100%"></picture>
<h3>Pick a line, and it opens</h3>
<p>One click lists every tucked icon by name. The one you pick opens as if you had clicked it in the bar.</p>
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/choose-night.svg"><img src="docs/choose.svg" alt="Five pins with a box under each. Two are ticked and jump into the pocket" width="100%"></picture>
<h3>You choose who hides</h3>
<p>Tick an icon to tuck it, tick it again to bring it back. macOS remembers your choice, also after a restart.</p>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/tape-night.svg"><img src="docs/tape.svg" alt="A tape measure rolls out and pushes every pin out of the picture" width="100%"></picture>
<h3>The trick is a tape measure</h3>
<p>Tuck's divider grows to 10,000 points. That doesn't fit, so macOS moves everything left of it off screen.</p>
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/small-night.svg"><img src="docs/small.svg" alt="A needle sews a few lines of code and then lies still" width="100%"></picture>
<h3>Small, and mostly asleep</h3>
<p>About 200 lines of Swift. Apart from a daily update check, Tuck only does something when you click it.</p>
</td>
</tr>
</table>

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

The images in `docs/` are drawn by code: `python3 docs/draw.py` makes the denim, `swift icon.swift docs/icon.png && swift docs/visuals.swift` the others. Those come out about twice the size; the committed ones are re-encoded losslessly (Pillow, `optimize=True`), so redo that step after regenerating.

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

---

<p align="center"><sub>The denim, the pins and every stitch are drawn by <a href="docs/draw.py">350 lines of Python</a>, not by an image model.<br>It also comes in black: switch GitHub to dark mode.</sub></p>
