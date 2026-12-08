#!/usr/bin/env bash
# Cloudflare Pages build command: `bash scripts/build.sh` (build output directory: `public`).
#
# Installs the pinned Zola itself, checksum-verified, so the version lives in Git rather than in a ZOLA_VERSION
# variable in the Pages settings. (Cloudflare installs ZOLA_VERSION before the build command runs, so setting it
# in here would have no effect.) Keep ZOLA_VERSION in step with the Zola in flake.lock.
#
# main builds the live site without drafts; every other branch is a preview, built with drafts and linked to its
# own preview URL.
set -euo pipefail

ZOLA_VERSION=0.23.6
# sha256 of zola-v$ZOLA_VERSION-x86_64-unknown-linux-musl.tar.gz, as published on the GitHub release
ZOLA_SHA256=7d77a4220a4f699cba2fc0e0c7859f780e887e269159ad4fab90e11ea16c906f

if [ "$(zola --version 2>/dev/null || true)" != "zola $ZOLA_VERSION" ]; then
  if [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then
    echo "Install Zola $ZOLA_VERSION (for example with nix develop) and run again." >&2
    exit 1
  fi
  dir="$(mktemp -d)"
  tarball="zola-v$ZOLA_VERSION-x86_64-unknown-linux-musl.tar.gz"
  curl -fsSL -o "$dir/$tarball" "https://github.com/getzola/zola/releases/download/v$ZOLA_VERSION/$tarball"
  echo "$ZOLA_SHA256  $dir/$tarball" | sha256sum -c -
  tar -xzf "$dir/$tarball" -C "$dir" zola
  PATH="$dir:$PATH"
fi
zola --version

if [ "${CF_PAGES_BRANCH:-}" = "main" ]; then
  zola build --force
else
  zola build --force --drafts --base-url "${CF_PAGES_URL:?CF_PAGES_URL is not set}"
fi
