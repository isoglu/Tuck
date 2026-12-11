# Tuck

One icon for a crowded Mac menu bar.

Tuck hides the menu bar icons you don't need to see behind a single icon. Click it and every tucked icon is listed on its own line. Pick one and it opens as if you had clicked it in the bar.

Tuck is about 200 lines of Swift. It doesn't run anything in the background: it only does work when you click its icon.

## Install

1. Download `Tuck-<version>.dmg` from [Releases](https://github.com/isoglu/tuck/releases), open it and drag Tuck to Applications.
2. Open Tuck. The first time, macOS says it can't check Tuck for malware, because Tuck isn't notarized by Apple. Go to System Settings → Privacy & Security, scroll down and click **Open Anyway**. You only need to do this once.
3. Allow Tuck under System Settings → Privacy & Security → **Accessibility**. Tuck needs this to read, click and move menu bar icons.
4. Optional: in Tuck's menu, choose **Open at Login**.

Tuck needs macOS 13 or later. It has been tested on macOS 26.

## Use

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

Tuck updates itself with [Sparkle](https://sparkle-project.org). Once a day it checks the latest GitHub release and downloads any update in the background. The update is installed when Tuck next quits or the Mac restarts. Every update carries an EdDSA signature, and Tuck refuses any update that fails the check. You can also choose **Check for Updates…** in the menu.

## Build from source

```sh
./build.sh
```

This needs the Xcode Command Line Tools. The script downloads Sparkle 2.10.1 and checks its SHA-256, then builds Tuck, installs it in `~/Applications` and starts it. It signs with a code-signing identity called "Tuck Signing" if your keychain has one (set `TUCK_SIGN` to use another). Otherwise it signs ad hoc, and macOS then asks for the Accessibility permission again after every build.

Self-check: `~/Applications/Tuck.app/Contents/MacOS/Tuck --selftest`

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
