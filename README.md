# samtee.uk

Personal site for Sam Larcombe Tee, deployed to **https://samtee.uk**. It is a hand-written static site in a
De Stijl style: a full-bleed Mondrian grid of heavy black lines with red, yellow and blue fields. It has no
build step: `public/` is the whole deployable site. Two buttons switch to a plain single-column layout and to a
dark theme (see Notes); without JavaScript they are hidden and visitors get the grid in their system theme.

## Layout

| Path | Contents |
|---|---|
| `public/index.html`, `public/style.css` | Home page and the stylesheet shared by every page |
| `public/layout.js` | The plain layout and dark theme switches: the site's only script |
| `public/Sam-Larcombe-Tee-CV.pdf` | The CV, linked from the home page as a download |
| `public/404.html`, `public/404.css` | Page served for unknown paths |
| `public/favicon.svg` | Mondrian favicon; T3 Code also finds it here as the project icon |
| `public/apple-touch-icon.png`, `public/social-preview.png` | PNGs rendered with resvg (see below) |
| `public/fonts/` | Self-hosted Inter (SIL OFL, licence alongside) |
| `public/_headers` | Cloudflare headers: strict CSP and long-lived caching for fonts |
| `public/robots.txt`, `public/humans.txt`, `public/llms.txt`, `public/.well-known/security.txt` | Plain-text files for crawlers and people |
| `assets/social-preview.svg` | Source of the Open Graph / Twitter card image (not deployed) |
| `assets/favicon-preview.svg` | Preview favicon, the same grid in negative, used only by `nix run .` (not deployed) |
| `cv/cv.tex` | Source of the public CV PDF |

Pages link `style.css` relatively, and fonts, the favicon, the PNGs and the PDF
absolutely (`/fonts/…`, `/favicon.svg`, `/Sam-Larcombe-Tee-CV.pdf`).

## Other branches

- `geometric`: the alternative design (geometric abstraction: Suprematist and Bauhaus circles, wedges and
  diagonals, with a light/dark toggle), with the same content, icons and plain-text files.
- `archive/zola`: the previous Zola site, kept for reference.

## CV

The site has no HTML CV: the home page links to `public/Sam-Larcombe-Tee-CV.pdf` as a download. That PDF is
built from `cv/cv.tex`, which is the base CV (`~/Projects/phd/cv.tex`) with the References section, phone
number and supervisor names removed. After editing `cv/cv.tex`, run `nix run .#cv` to rebuild the PDF into
`public/`. The PDF is committed because Cloudflare deploys `public/` as is.

## Icons and social preview

`public/apple-touch-icon.png` (180×180) is rendered from `public/favicon.svg`, and `public/social-preview.png`
(1200×630) from `assets/social-preview.svg`. After editing either SVG, run `nix run .#icons` to re-render
both with resvg, using Inter from nixpkgs rather than system fonts.

## Run locally

```sh
nix run .            # serves a preview of public/ on http://127.0.0.1:8000 (PORT=xxxx to change)
nix fmt .            # format flake.nix with alejandra
nix develop          # shell with python3, alejandra, resvg and LaTeX
```

`nix run .` serves a copy of `public/` with the preview favicon swapped in, so local tabs stand out from the
live site; nothing else differs. It serves the committed or staged state, because flakes only see files Git
knows about.
It does not apply `_headers`, so the CSP can only be checked on Cloudflare.

## Deploy

Cloudflare Pages builds from the GitHub push mirror of the Forgejo repo. Pushing to `main` deploys to
samtee.uk. Pages project settings:

| Setting | Value |
|---|---|
| Production branch | `main` |
| Framework preset | None |
| Build command | none (leave empty) |
| Build output directory | `public` |

`.github/workflows/deploy.yml` is a manual fallback (`workflow_dispatch`) that uploads `public/` with Wrangler
(`pages deploy public --project-name=samtee`). It needs the `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`
secrets.

## Notes

- Colours come only from the akhlus base16 palette (`theme.toml`), and all text pairs meet WCAG AAA. Accents
  are used as fills, never as text.
- Set reading text in `rem`, not `vw`: browser zoom narrows the viewport, so `vw`-only sizes never grow (WCAG
  1.4.4). Only the name and the nav use `vw`, capped so they fit their cells at large text
  sizes.
- To do (accessibility): the CV PDF is untagged (`pdfinfo` reports `Tagged: no`), so screen readers get its text
  but no headings or lists. It is the only full CV now that the HTML CV is gone. Either tag it from `cv/cv.tex`
  (LaTeX tagging may clash with `ocgcolorlinks`, `titlesec` or pdfTeX, so check a test build with `pdfinfo`) or
  restore an HTML CV.
- Dark theme: `style.css` follows `prefers-color-scheme` unless `data-theme` is set on `<html>`, so the two
  dark variable blocks there must stay identical. Dark grey cells (base01) sit between black lines (base00), so
  the grid stays drawn without light lines glaring on black.
- Switches: `layout.js` toggles `data-layout="plain"` and `data-theme="dark"|"light"` on `<html>`, remembers each
  choice in `localStorage` and applies it before first paint. The buttons (`aria-pressed`) sit in two grid cells
  under the nav, inside the `<header>`, and follow the nav links in the tab order. Switched on, a cell becomes a
  colour field (yellow for plain, blue for dark) and its square fills in. Without JavaScript the buttons stay
  hidden and the cells are empty white rectangles.
- Plain layout: in `style.css` the `[data-layout="plain"]` rules turn the grid into one 44rem column in DOM
  order: no colour fields, sentence-case headings, larger text, and black rules between sections. Keep both
  layouts, in both themes, in mind when editing the HTML or CSS.
- The site's only JavaScript is `layout.js`, which `script-src 'self'` covers. Otherwise the CSP in
  `public/_headers` allows only the scripts Cloudflare injects: same-origin `/cdn-cgi/` scripts such as email
  obfuscation, the Web Analytics beacon, and the inline bot-detection script, which carries a fixed nonce that
  Cloudflare copies from the header. Inline styles stay blocked, so keep all CSS in `style.css` and add no
  `style=""` attributes or `<style>` blocks.
- Deliberately left out: the phone number, the photo, the referees and supervisor names. Marks appear only in
  the CV PDF. Contact is `sl2110@cantab.ac.uk`.
