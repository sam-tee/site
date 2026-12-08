+++
title = "Markdown style guide"
description = "Every Markdown feature the blog styles, in one place, to check how they look."
date = 2026-12-08
# A draft: built by `nix run .` and on Cloudflare preview branches, never on main.
draft = true
+++

This post shows each piece of Markdown the templates style. It stays a draft, so it never reaches the live
site, but `nix run .` and branch previews include it. Use it to check the styles after changing `style.css`.

## Text

Paragraphs are set at 18px in a column about 65 characters wide. Inline elements: **bold**, *italic*,
`inline code`, a [link to the home page](/), and an external link to
[the Git server](https://git.samtee.party/sam-tee). Smart punctuation turns "quotes", -- dashes and ... into
their typographic forms.

### A third-level heading

Headings are real `h2` and `h3` elements. Each `h2` gets the small square that marks sections on the home page.

## Lists

- Unordered lists use square bullets
- A second item, long enough to wrap onto a second line, so the hanging indent can be checked against the
  text above it
  - A nested item

1. Ordered lists keep their numbers
2. A second step

Definition list
: A term followed by its definition.

## Quotes and alerts

> A blockquote, ruled in yellow like the fields on the home page.

> [!NOTE]
> An alert. Its type is written out as a label, so it is not shown by colour alone.

> [!WARNING]
> A warning alert.

## Code

```python
import numpy as np

def magnetisation(spins: np.ndarray) -> float:
    """Mean spin of a lattice of ±1 values."""
    return float(spins.mean())  # between -1 and 1
```

```nix
{pkgs, ...}: {
  environment.systemPackages = [pkgs.zola];
}
```

## Tables

| Model | Transition | Error |
|---|---|---|
| γ–Reθ | Bypass | 4% |
| k–kL–ω | Natural | 7% |

## Images and rules

For a post with images, make it a folder, `content/blog/<slug>/index.md`, put the images beside it, and write
`![alt text](image.png)`. Images scale down to the column width.

---

A footnote marker follows this sentence.[^1]

[^1]: Footnotes collect at the bottom of the post, with links back.
