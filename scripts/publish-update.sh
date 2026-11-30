#!/bin/sh
# publish-update.sh <Fractile.zip>: offers the zip to every release build of Fractile through
# the in-app updater (src/updater.rs). It writes release/fractile/files/<sha256>/Fractile.zip and
# the stable channel's manifest, release/fractile/desktop/stable.json, then publishes them with the
# site (scripts/publish-site.sh). The zip must hold exactly the notarized, stapled Fractile.app
# that scripts/package-dmg.sh made for app/Info.plist's version; the updater checks its size,
# SHA-256, bundle ID, team and notarization before installing it.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
zip=${1:?usage: $0 <Fractile.zip>}
version=$(/usr/bin/plutil -extract CFBundleShortVersionString raw "$root/app/Info.plist")
origin=$(git -C "$root" remote get-url origin)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# The zip must hold the stapled app this version built.
/usr/bin/ditto -x -k "$zip" "$tmp/check"
[ "$(ls "$tmp/check")" = "Fractile.app" ] || { echo "$zip must hold exactly Fractile.app." >&2; exit 1; }
built=$(/usr/bin/plutil -extract CFBundleShortVersionString raw "$tmp/check/Fractile.app/Contents/Info.plist")
[ "$built" = "$version" ] || { echo "$zip is $built, not $version." >&2; exit 1; }
/usr/bin/xcrun stapler validate "$tmp/check/Fractile.app" >/dev/null
/usr/sbin/spctl --assess --type execute "$tmp/check/Fractile.app"

sha256=$(/usr/bin/shasum -a 256 "$zip" | cut -d' ' -f1)
size=$(/usr/bin/stat -f %z "$zip")
release="$tmp/release"
if git clone -q --depth 1 --branch gh-pages "$origin" "$tmp/published" 2>/dev/null \
  && [ -d "$tmp/published/release" ]; then
  cp -R "$tmp/published/release" "$release"
fi
mkdir -p "$release/fractile/desktop" "$release/fractile/files"
manifest="$release/fractile/desktop/stable.json"
previous=0
if [ -f "$manifest" ]; then
  previous=$(sed -n 's/^ *"sequence": *\([0-9]*\).*/\1/p' "$manifest" | head -1)
fi
sequence=$((${previous:-0} + 1))
# Keep the release before this one, so an update already downloading can finish.
keep=""
if [ -f "$manifest" ]; then
  keep=$(sed -n 's|.*"url": *"\.\./files/\([0-9a-f]*\)/.*|\1|p' "$manifest" | head -1)
fi
for dir in "$release/fractile/files"/*; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  [ "$name" = "$keep" ] || [ "$name" = "$sha256" ] || rm -rf "$dir"
done
mkdir -p "$release/fractile/files/$sha256"
cp "$zip" "$release/fractile/files/$sha256/Fractile.zip"
cat > "$manifest" <<JSON
{
  "schema": 1,
  "app": "fractile",
  "artifact": "desktop",
  "channel": "stable",
  "sequence": $sequence,
  "published_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "release": {
    "version": "$version",
    "notes_url": "https://github.com/pmorris24/fractile/releases/tag/v$version",
    "rollout_percent": 100,
    "targets": {
      "macos-arm64": {
        "url": "../files/$sha256/Fractile.zip",
        "size": $size,
        "sha256": "$sha256"
      }
    },
    "distributions": [
      {
        "kind": "direct"
      }
    ],
    "revoked_versions": []
  }
}
JSON
"$root/scripts/publish-site.sh" "$release"
echo "offered Fractile $version to the updater (sequence $sequence)"
