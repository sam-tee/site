+++
title = "One flake for every machine"
description = "Infrastructure · Nix and self-hosting."
weight = 4
template = "prose.html"
+++

*Infrastructure · Nix and self-hosting.*

**dendrix** is a single Nix flake that defines every machine I use and every
service I host, including the Git server that holds the code on this site.

- **8 hosts** of four kinds: NixOS desktops and servers, a nix-darwin MacBook,
  and Chromebook tablets running my fork of Mobile NixOS.
- **25+ self-hosted services**, each declared once with its host, port and
  subdomain, then wired to the right machine automatically.
- **CI on its own infrastructure:** every package and system is built nightly
  and pushed to a self-hosted binary cache.
- **One theme everywhere:** a single base16 palette generates the desktop,
  editor and terminal themes.
- Secrets with sops-nix and per-machine age keys.

<p class="projlink"><a href="https://git.samtee.party/sam-tee/dendrix">Code ↗</a></p>
