#!/bin/sh
# publish-site.sh: publishes website/ to the gh-pages branch, which GitHub Pages serves at
# https://pmorris24.github.io/fractile/. The download buttons link to the latest GitHub release's
# Fractile.dmg, so a new release needs no site change; raise the version shown in
# website/index.html when you release.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$root/website/." "$tmp/"
touch "$tmp/.nojekyll"
git -C "$tmp" init -q -b gh-pages
git -C "$tmp" add -A
git -C "$tmp" -c user.name="$(git -C "$root" config user.name)" \
  -c user.email="$(git -C "$root" config user.email)" commit -qm "Publish site"
git -C "$tmp" push -qf "$(git -C "$root" remote get-url origin)" gh-pages
echo "published website/ to gh-pages"
