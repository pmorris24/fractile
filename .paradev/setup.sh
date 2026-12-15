#!/usr/bin/env bash
# Paradev workspace setup: copy untracked files from the main checkout, then fetch crates.
# Safe to run again.
set -euo pipefail
root="${SUPERSET_ROOT_PATH:-}"
if [ -n "$root" ] && [ "$root" != "$PWD" ]; then
  # Local secrets, if any (none are needed today). Never overwrite.
  for f in "$root"/.env "$root"/.env.*; do
    [ -f "$f" ] && cp -n "$f" . || true
  done
  # Warm build cache: an APFS clone of target/ costs no extra disk until files change.
  if [ -d "$root/target" ] && [ ! -e target ]; then
    cp -cR "$root/target" target || rm -rf target
  fi
fi
cargo fetch --locked
