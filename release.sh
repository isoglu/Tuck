#!/bin/zsh
# Makes a release of the version in VERSION: dist/Tuck-<version>.dmg for people, plus Tuck-<version>.zip and
# appcast.xml for Sparkle, then asks before publishing them as a GitHub release.
# Needs the "Tuck Signing" identity and Sparkle's private EdDSA key in this Mac's keychain.
set -e
cd "${0:a:h}"
REPO=isoglu/Tuck
V=$(<VERSION)
[ -z "$(git status --porcelain)" ] || { echo "commit your changes first"; exit 1; }
! git rev-parse -q --verify "refs/tags/v$V" >/dev/null || { echo "v$V is already tagged: raise VERSION first"; exit 1; }

TMP=$(mktemp -d)
./build.sh "$TMP"
mkdir -p dist "$TMP/dmg"
ditto -c -k --keepParent "$TMP/Tuck.app" "dist/Tuck-$V.zip"
mv "$TMP/Tuck.app" "$TMP/dmg/"
ln -s /Applications "$TMP/dmg/Applications"
hdiutil create -quiet -volname Tuck -srcfolder "$TMP/dmg" -ov -format UDZO "dist/Tuck-$V.dmg"

# Sparkle reads the newest release's appcast.xml; it names the zip, and the EdDSA signature proves we made it
SIG=$(vendor/bin/sign_update "dist/Tuck-$V.zip")
cat > dist/appcast.xml <<EOF
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Tuck</title>
    <item>
      <title>Tuck $V</title>
      <pubDate>$(LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000")</pubDate>
      <sparkle:version>$V</sparkle:version>
      <sparkle:shortVersionString>$V</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>13.0</sparkle:minimumSystemVersion>
      <sparkle:releaseNotesLink>https://github.com/$REPO/releases/tag/v$V</sparkle:releaseNotesLink>
      <enclosure url="https://github.com/$REPO/releases/download/v$V/Tuck-$V.zip" $SIG type="application/octet-stream"/>
    </item>
  </channel>
</rss>
EOF
echo "built: dist/Tuck-$V.dmg, dist/Tuck-$V.zip, dist/appcast.xml"

read -r "ok?Publish v$V to github.com/$REPO? [y/N] " || true
[ "$ok" = y ] || { echo "not published"; exit 0; }
git push -q origin HEAD  # the release tag goes on GitHub's main, so it must hold what was just built
gh release create "v$V" "dist/Tuck-$V.dmg" "dist/Tuck-$V.zip" dist/appcast.xml --repo "$REPO" --title "Tuck $V" --generate-notes
