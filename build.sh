#!/bin/zsh
# Builds Tuck.app. No Xcode project.
#   ./build.sh         build, install in ~/Applications and start it
#   ./build.sh <dir>   only build <dir>/Tuck.app (release.sh does this)
set -e
cd "${0:a:h}"
REPO=isoglu/Tuck
VERSION=$(<VERSION)
SPARKLE=2.10.1
SPARKLE_SHA256=1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27
# public half of the EdDSA key that signs updates; the private half stays in the release Mac's keychain
SPARKLE_KEY=VVO1Zog4lXRIJHnrTrgTSM64fNzeDbpacTxqhLxY564=
# a stable identity keeps the Accessibility permission across updates; ad hoc loses it on every build
SIGN=${TUCK_SIGN:-Tuck Signing}

# Sparkle, pinned to one release and checked against its published SHA-256
if [ ! -f vendor/LICENSE ]; then
  mkdir -p vendor
  curl -fsSL -o vendor/Sparkle.tar.xz "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE/Sparkle-$SPARKLE.tar.xz"
  echo "$SPARKLE_SHA256  vendor/Sparkle.tar.xz" | shasum -a 256 -c --quiet
  tar -xf vendor/Sparkle.tar.xz -C vendor Sparkle.framework bin LICENSE
fi

OUT=${1:-$(mktemp -d)}
APP=$OUT/Tuck.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources"
swiftc -O Tuck.swift -F vendor -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks -o "$APP/Contents/MacOS/Tuck"
FW="$APP/Contents/Frameworks/Sparkle.framework"
ditto vendor/Sparkle.framework "$FW"
cp vendor/LICENSE "$APP/Contents/Resources/Sparkle LICENSE.txt"  # Sparkle's MIT license must travel with it
# headers and module maps are build-time only, the runtime never reads them (~220 K back);
# the signing loop below re-seals the framework without them
rm -rf "$FW/Versions/B/Headers" "$FW/Versions/B/PrivateHeaders" "$FW/Versions/B/Modules" "$FW/Headers" "$FW/PrivateHeaders" "$FW/Modules"

ICONS=$(mktemp -d)
mkdir "$ICONS/Tuck.iconset"
swift icon.swift "$ICONS/icon.png"
for s in 16 32 128 256 512; do
  sips -z $s $s "$ICONS/icon.png" --out "$ICONS/Tuck.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s * 2)) $((s * 2)) "$ICONS/icon.png" --out "$ICONS/Tuck.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONS/Tuck.iconset" -o "$APP/Contents/Resources/Tuck.icns"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.isoglu.tuck</string>
  <key>CFBundleName</key><string>Tuck</string>
  <key>CFBundleExecutable</key><string>Tuck</string>
  <key>CFBundleIconFile</key><string>Tuck</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>SUFeedURL</key><string>https://github.com/$REPO/releases/latest/download/appcast.xml</string>
  <key>SUPublicEDKey</key><string>$SPARKLE_KEY</string>
  <key>SUEnableAutomaticChecks</key><true/>
  <key>SUAutomaticallyUpdate</key><true/>
</dict></plist>
EOF

if ! security find-identity -p codesigning | grep -q "\"$SIGN\""; then
  echo "no '$SIGN' identity in the keychain: signing ad hoc, so Accessibility must be granted again after every build"
  SIGN=-
fi
# Sparkle ships ad hoc signed: sign its helpers from the inside out, then the app
F=$APP/Contents/Frameworks/Sparkle.framework/Versions/B
for code in "$F"/XPCServices/*.xpc "$F/Autoupdate" "$F/Updater.app" "$APP/Contents/Frameworks/Sparkle.framework" "$APP"; do
  codesign --force --preserve-metadata=entitlements -s "$SIGN" "$code"
done
"$APP/Contents/MacOS/Tuck" --selftest

if [ -n "$1" ]; then exit 0; fi
INSTALLED=~/Applications/Tuck.app
# the app in place goes to the Trash, never rm
if [ -e "$INSTALLED" ]; then
  osascript -e 'quit app id "com.isoglu.tuck"' 2>/dev/null || true
  mv "$INSTALLED" ~/.Trash/"Tuck $(date +%Y%m%d-%H%M%S).app"
fi
mv "$APP" "$INSTALLED"
open "$INSTALLED"
echo "installed: $INSTALLED"
