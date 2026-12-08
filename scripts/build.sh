#!/usr/bin/env bash
# Cloudflare Pages build command: `bash scripts/build.sh` (build output directory: `public`).
#
# Installs the pinned Zola itself, checksum-verified, so this archived branch keeps building with the Zola it was
# written for (0.20.0, as in flake.lock) whatever Zola the live site uses. Zola 0.20.0 has no musl release, so this
# is the glibc build, which needs glibc 2.35 (Cloudflare's Ubuntu 22.04 build image has it).
#
# This branch is only ever a preview, so the site is built for its own preview URL and links stay on it.
set -euo pipefail

ZOLA_VERSION=0.20.0
# sha256 of zola-v$ZOLA_VERSION-x86_64-unknown-linux-gnu.tar.gz, as published on the GitHub release
ZOLA_SHA256=ca7ed5b33a739c5b5b35a0e207e5c3578a652cd12b61c675763b3ff34c322d08

if [ "$(zola --version 2>/dev/null || true)" != "zola $ZOLA_VERSION" ]; then
  if [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then
    echo "Install Zola $ZOLA_VERSION (for example with nix develop) and run again." >&2
    exit 1
  fi
  dir="$(mktemp -d)"
  tarball="zola-v$ZOLA_VERSION-x86_64-unknown-linux-gnu.tar.gz"
  curl -fsSL -o "$dir/$tarball" "https://github.com/getzola/zola/releases/download/v$ZOLA_VERSION/$tarball"
  echo "$ZOLA_SHA256  $dir/$tarball" | sha256sum -c -
  tar -xzf "$dir/$tarball" -C "$dir" zola
  PATH="$dir:$PATH"
fi
zola --version

if [ -n "${CF_PAGES_URL:-}" ]; then
  zola build --force --base-url "$CF_PAGES_URL"
else
  zola build --force
fi
