"""Cut the site's web fonts from their sources (run by `nix run .#fonts`; see flake.nix).

Usage: fonts.py INTER_VARIABLE_TTF ARCHIVO_VARIABLE_TTF LILEX_VARIABLE_TTF OUT_DIR

- Inter (body text): both axes (opsz, wght) kept; Latin plus the Greek, maths, arrows and super/subscripts a
  physics blog needs.
- Archivo (display text): pinned to its widest width (wdth 125) and weights 600-900, Latin only. Characters it
  lacks fall back to Inter through the CSS font stack.
- Lilex (code): weights 400-700, the same ranges as Inter plus box drawing.

All three are SIL OFL 1.1 with no Reserved Font Name, so the cut files may keep their names. Timestamps are not
recalculated, so the output is byte-for-byte reproducible.
"""

import io
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

LATIN = "U+0000-017F,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2190-2195,U+2212,U+FEFF,U+FFFD"
SCIENCE = "U+0370-03FF,U+2070-209F,U+2100-214F,U+2190-21FF,U+2200-22FF"
BOX = "U+2500-259F"


def cut(src: str, out: Path, unicodes: str, limits: dict | None = None) -> None:
    font = TTFont(src, recalcTimestamp=False)
    if limits:
        font = instantiateVariableFont(font, limits)
        # reload, so the subsetter sees the instanced tables rather than lazily loaded originals
        buf = io.BytesIO()
        font.save(buf)
        buf.seek(0)
        font = TTFont(buf, recalcTimestamp=False)
    opts = subset.Options()
    opts.flavor = "woff2"
    opts.layout_features = ["*"]
    opts.name_IDs = ["*"]
    opts.notdef_outline = True
    opts.unicodes = subset.parse_unicodes(unicodes)
    subsetter = subset.Subsetter(opts)
    subsetter.populate(unicodes=opts.unicodes)
    subsetter.subset(font)
    font.flavor = "woff2"
    font.save(out)
    print(f"{out.name}: {out.stat().st_size // 1024} KB")


def main() -> None:
    inter, archivo, lilex, out_dir = sys.argv[1:5]
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    cut(inter, out / "inter.woff2", f"{LATIN},{SCIENCE}")
    cut(archivo, out / "archivo-expanded.woff2", LATIN, {"wdth": 125, "wght": (600, 900)})
    cut(lilex, out / "lilex.woff2", f"{LATIN},{SCIENCE},{BOX}", {"wght": (400, 700)})


if __name__ == "__main__":
    main()
