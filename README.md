# samtee.uk

> **This is the `geometric` branch: the alternative design.** It is not the live site: `main` holds the live
> De Stijl design.

Personal site for Sam Larcombe Tee, deployed to **https://samtee.uk**. This branch is a hand-written static
site in a geometric-abstraction style: Suprematist and Bauhaus circles, wedges and diagonals. It follows the
system theme, with a light/dark toggle (`public/theme.js`) that remembers the choice. Without JavaScript the
toggle stays hidden. There is no build step: `public/` is the whole deployable site.

## Layout

| Path | Contents |
|---|---|
| `public/index.html`, `public/style.css` | Home page and the stylesheet shared by every page |
| `public/theme.js` | Light/dark toggle, the only JavaScript |
| `public/cv/` | HTML version of the CV, linking to `public/Sam-Larcombe-Tee-CV.pdf` |
| `public/404.html`, `public/404.css` | Page served for unknown paths |
| `public/favicon.svg` | Mondrian favicon (shared with `main`); T3 Code also finds it here as the project icon |
| `public/apple-touch-icon.png`, `public/social-preview.png` | PNGs rendered with resvg (see below) |
| `public/fonts/` | Self-hosted Inter (SIL OFL, licence alongside) |
| `public/_headers` | Cloudflare headers: strict CSP and long-lived caching for fonts |
| `public/robots.txt`, `public/humans.txt`, `public/llms.txt`, `public/.well-known/security.txt` | Plain-text files for crawlers and people |
| `assets/social-preview.svg` | Source of the Open Graph / Twitter card image (not deployed; the De Stijl image from `main`) |
| `assets/favicon-preview.svg` | Preview favicon, the same grid in negative, used only by `nix run .` (not deployed) |
| `cv/cv.tex` | Source of the public CV PDF |

Pages link `style.css` relatively (`../style.css` from `cv/`), and fonts, the favicon, the PNGs and the PDF
absolutely (`/fonts/…`, `/favicon.svg`, `/Sam-Larcombe-Tee-CV.pdf`).

## Other branches

- `main`: the live De Stijl design (a Mondrian grid, light only, no JavaScript). This branch was cut from it
  and differs only in `public/index.html`, `public/style.css`, `public/theme.js`, `public/cv/index.html`,
  `public/_headers` (`script-src 'self'` for `theme.js`) and this README.
- `archive/zola`: the previous Zola site, kept for reference.

## CV

`public/cv/` is an HTML version of the CV, and links to `public/Sam-Larcombe-Tee-CV.pdf`. That PDF is built from
`cv/cv.tex`, which is the base CV (`~/Projects/phd/cv.tex`) with the References section, phone number and
supervisor names removed. The HTML version also leaves out marks, which only the PDF gives. After editing
`cv/cv.tex`, run `nix run .#cv` to rebuild the PDF into `public/`. The PDF is committed because Cloudflare
deploys `public/` as is.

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
samtee.uk. This branch only reaches samtee.uk if it is merged into `main`, although if preview deployments
are enabled for all branches, pushing it gives a `*.pages.dev` preview. Pages project settings:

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

- Colours come only from the akhlus base16 palette (`theme.toml`), and all text pairs meet WCAG AAA in
  light and dark mode. Accents are used as fills, never as text.
- The CSP in `public/_headers` allows same-origin scripts (`theme.js` and Cloudflare's `/cdn-cgi/` scripts), the
  Web Analytics beacon, and Cloudflare's inline bot-detection script, which carries a fixed nonce that Cloudflare
  copies from the header. Inline styles stay blocked, so keep all CSS in `style.css` and JavaScript in
  `theme.js`, and add no `style=""` attributes or `<style>` blocks.
- Deliberately left out: the phone number, the photo, the referees and supervisor names. Marks appear only in
  the CV PDF. Contact is `sl2110@cantab.ac.uk`.
