#!/bin/sh
# publish-site.sh [release-dir]: publishes website/ to the gh-pages branch, which GitHub Pages
# serves at https://pmorris24.github.io/fractile/. The page shows app/Info.plist's version, and
# its download buttons link to the latest GitHub release's Fractile.dmg.
#
# The branch also holds release/, the update manifest and zip the in-app updater reads
# (src/updater.rs). It is carried over from the published branch, or taken from release-dir when
# scripts/publish-update.sh passes one. Each publish is one fresh commit, so old zips don't pile up.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
origin=$(git -C "$root" remote get-url origin)
version=$(/usr/bin/plutil -extract CFBundleShortVersionString raw "$root/app/Info.plist")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/site"
cp -R "$root/website/." "$tmp/site/"
sed -i '' "s/Version [0-9][0-9.]*/Version $version/" "$tmp/site/index.html"
touch "$tmp/site/.nojekyll"
if [ $# -ge 1 ]; then
  cp -R "$1" "$tmp/site/release"
elif git clone -q --depth 1 --branch gh-pages "$origin" "$tmp/published" 2>/dev/null \
  && [ -d "$tmp/published/release" ]; then
  cp -R "$tmp/published/release" "$tmp/site/release"
fi
git -C "$tmp/site" init -q -b gh-pages
git -C "$tmp/site" add -A
git -C "$tmp/site" -c user.name="$(git -C "$root" config user.name)" \
  -c user.email="$(git -C "$root" config user.email)" commit -qm "Publish site $version"
git -C "$tmp/site" push -qf "$origin" gh-pages
echo "published website/ (version $version) to gh-pages"
