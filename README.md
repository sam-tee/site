# samtee.uk

Personal site for Sam Larcombe Tee, deployed to **https://samtee.uk**. The home page is hand-written in a De
Stijl style: a full-bleed Mondrian grid of heavy black lines with red, yellow and blue fields. Everything else
(the blog and any other pages) is Markdown that [Zola](https://www.getzola.org/) renders in the same design's
plain single-column layout. Two buttons on the home page switch to that plain layout and to a dark theme (see
Notes); without JavaScript they are hidden and visitors get the grid in their system theme.

## Layout

| Path | Contents |
|---|---|
| `templates/index.html` | The home page: hand-written HTML, templated only for the Writing link and cell |
| `templates/base.html` | Shared shell of every Markdown page: plain layout, masthead, theme switch, footer |
| `templates/page.html`, `templates/post.html`, `templates/blog.html` | A Markdown page, a blog post, the blog index |
| `templates/components/post-item.html` | One entry in a list of posts, used by the home page and `/blog/` |
| `templates/404.html`, `static/404.css` | Page served for unknown paths |
| `content/blog/` | Blog posts in Markdown; `_index.md` configures the section and its Atom feed |
| `static/style.css` | The stylesheet shared by every page |
| `static/layout.js` | The plain layout and dark theme switches: the site's only script |
| `static/Sam-Larcombe-Tee-CV.pdf` | The CV, linked from the home page as a download |
| `static/favicon.svg` | Mondrian favicon; T3 Code also finds it here as the project icon |
| `static/favicon-preview.svg` | The same grid in negative, used under `zola serve` so local tabs stand out |
| `static/apple-touch-icon.png`, `static/social-preview.png` | PNGs rendered with resvg (see below) |
| `static/fonts/` | Self-hosted fonts cut by `nix run .#fonts` (see Fonts), with their SIL OFL licences |
| `static/_headers` | Cloudflare headers: strict CSP and long-lived caching for fonts |
| `static/robots.txt`, `static/humans.txt`, `static/llms.txt`, `static/.well-known/security.txt` | Plain-text files for crawlers and people |
| `highlight/destijl.json` | Code highlighting theme (TextMate JSON) in the site's colours |
| `zola.toml` | Zola configuration |
| `scripts/build.sh` | The Cloudflare Pages build command: installs the pinned Zola and builds |
| `scripts/fonts.py` | Cuts the web fonts from their sources (run by `nix run .#fonts`) |
| `assets/social-preview.svg` | Source of the Open Graph / Twitter card image (not deployed) |
| `cv/cv.tex` | Source of the public CV PDF |

Zola copies `static/` into the site as is, and builds into `public/` (gitignored: Cloudflare builds the site
itself, see Deploy). Pages link every asset absolutely (`/style.css`, `/fonts/…`, `/Sam-Larcombe-Tee-CV.pdf`).

## Writing

Add a post as `content/blog/<slug>.md`; it is published at `/blog/<slug>/`:

```markdown
+++
title = "Finding a 10 mm slab inside a whole brain"
description = "One sentence, shown under the title, in the list of posts and in link previews."
date = 2026-12-08
# updated = 2027-01-10    # optional
# draft = true            # leave out to publish
+++

The post, in Markdown. Use ## for sections: the title is the page's only h1.
```

- Run `nix run .` to see it at http://127.0.0.1:8000 with live reload. Drafts show there and on Cloudflare
  preview branches, never on `main`. `content/blog/markdown-style-guide.md` is a permanent draft showing every
  element the stylesheet handles: check it after changing `style.css`.
- For images, make the post a folder, `content/blog/<slug>/index.md`, put the images beside it and write
  `![alt text](image.png)`. Always give alt text.
- Any other `content/<name>.md` becomes a page at `/<name>/` through `templates/page.html`; link it from the
  nav in `templates/base.html` and `templates/index.html` if it should be found.
- Once the first post is published, the home page gains a Writing link in the nav and a Writing row laid out
  like Selected work: a label cell linking to `/blog/`, a cell for each of the three newest posts whose title
  links to it, and a blue field. Until then the home page is unchanged.
- The feed is at `/blog/atom.xml`. Code blocks are highlighted by language (`` ```python ``); an unknown
  language fails the build, so the mistake is caught.
- Zola 0.23 uses Tera v2, and Markdown content is itself templated: `{{` or `{%` in a post (in a code block too)
  must be wrapped in `{% raw %}…{% endraw %}`. Most Zola and Tera documentation online still describes Tera
  v1; see the Tera v2 docs and migration guide in the Tera repository.
- Known limitation: there is no maths rendering. Browser KaTeX or MathJax would need a script, and they set
  inline styles, which the CSP blocks. The likely route is converting LaTeX to MathML at build time (for example
  with Temml, run over `public/` after `zola build`), plus a self-hosted maths font. Markdown (`_`, `*`) and Tera
  (`{{`) would both need keeping away from the LaTeX.

## Fonts

| Font | Used for | File |
|---|---|---|
| Inter 4.1 | Body text, dates, the plain-layout nav | `inter-4.1.woff2` (~145 KB) |
| Archivo 2.001, widest width, weights 600–900 | Display: the name, labels, the grid nav, switches, project and post titles, post headings | `archivo-expanded-2.001.woff2` (~31 KB) |
| Lilex 2.700, weights 400–700 | Code; downloaded only on pages that show code | `lilex-2.700.woff2` (~46 KB) |

`nix run .#fonts` cuts them from their sources: Inter and Lilex from nixpkgs, Archivo from a pinned google/fonts
commit (see `archivoFor` in `flake.nix`). They are subset to Latin, plus Greek, maths symbols, arrows and
super/subscripts for Inter and Lilex; characters Archivo lacks fall back to Inter. The output is reproducible,
and committed because Cloudflare needs no Python. `/fonts/*` is cached as immutable for a year, so a font file
whose contents change must get a new name: update `flake.nix`, `style.css`, `404.css` and the preload links in
`templates/index.html` and `templates/base.html` together.

`style.css` sets `--display` (Archivo) and `--mono` (Lilex) beside `--sans` (Inter). It also turns on Inter's and
Archivo's capital forms (`case`) for text that is always in capitals, tabular digits for dates, and turns off
Lilex's ligatures in code, so `->` and `!=` show as typed. Archivo for display type is a deliberate exception
to the usual Inter-only rule.

## CV

The site has no HTML CV: the home page links to `static/Sam-Larcombe-Tee-CV.pdf` as a download. That PDF is
built from `cv/cv.tex`, which is the base CV (`~/Projects/phd/cv.tex`) with the References section, phone
number and supervisor names removed. After editing `cv/cv.tex`, run `nix run .#cv` to rebuild the PDF into
`static/`. The PDF is committed so that Cloudflare needs no LaTeX.

## Icons and social preview

`static/apple-touch-icon.png` (180×180) is rendered from `static/favicon.svg`, and `static/social-preview.png`
(1200×630) from `assets/social-preview.svg`. After editing either SVG, run `nix run .#icons` to re-render
both with resvg, using Inter from nixpkgs rather than system fonts.

## Run locally

```sh
nix run .            # zola serve with drafts and live reload on http://127.0.0.1:8000 (PORT=xxxx to change)
nix run .#fonts      # recut the web fonts into static/fonts/
nix build .#site     # the production build (no drafts) into the Nix store, as Cloudflare builds main
nix fmt .            # format flake.nix with alejandra
nix develop          # shell with zola, alejandra, resvg and LaTeX
```

`nix run .` must be run from the repo root and serves the working tree; it builds outside the repo. `nix build
.#site` sees only files Git knows about, so stage new files first. Neither applies `_headers`, so the CSP can only
be checked on Cloudflare (or with a local server that sends it).

## Deploy

Cloudflare Pages builds from the GitHub push mirror of the Forgejo repo with Zola. Pushing to `main` deploys to
samtee.uk; every other branch gets a preview deployment, behind a login, that includes drafts. Pages project
settings:

| Setting | Value |
|---|---|
| Production branch | `main` |
| Framework preset | None |
| Build command | `bash scripts/build.sh` |
| Build output directory | `public` |

`scripts/build.sh` installs the pinned Zola itself (the musl release from GitHub, checked against its sha256),
so no `ZOLA_VERSION` variable is needed in the Pages settings; Cloudflare installs that variable's version
before the build command runs, so setting it inside the script would not work. When nixpkgs moves to a new
Zola, update `ZOLA_VERSION` and `ZOLA_SHA256` in the script to match. `main`
builds without drafts; every other branch builds with drafts for its own preview URL, so absolute links (feed,
footnotes, canonical) stay on the preview.

### Previews

- Every branch is at `<branch>.samtee.pages.dev` (lower-cased, with `/` and other symbols turned into `-`), and
  every deployment at `<hash>.samtee.pages.dev`. Previews send `X-Robots-Tag: noindex`.
- They include drafts, so they are restricted: Pages settings > General > Enable access policy puts every
  `*.samtee.pages.dev` preview behind Cloudflare Access. samtee.uk and `samtee.pages.dev` stay public.
- Who may sign in is set in Cloudflare Zero Trust: the policy on the Access application for the previews, and
  the login methods (one-time email code, Google, GitHub) under Settings > Authentication.

`.github/workflows/deploy.yml` is a manual fallback (`workflow_dispatch`) that builds with `scripts/build.sh`, as
`main`, and uploads `public/` with Wrangler to the Pages project `samtee` (`pages deploy public
--project-name=samtee`). It needs the `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` secrets.

## Notes

- Colours come only from the akhlus base16 palette (`theme.toml`), and all text pairs meet WCAG AAA. Accents
  are used as fills, never as text, except in code blocks: on black, yellow (keywords) and blue (strings and
  numbers) meet AAA; red does not, so the highlighting theme leaves it out.
- Set reading text in `rem`, not `vw`: browser zoom narrows the viewport, so `vw`-only sizes never grow (WCAG
  1.4.4). Only the name and the nav use `vw`, capped so they fit their cells at large text sizes.
- To do (accessibility): the CV PDF is untagged (`pdfinfo` reports `Tagged: no`), so screen readers get its text
  but no headings or lists. It is the only full CV now that the HTML CV is gone. Either tag it from `cv/cv.tex`
  (LaTeX tagging may clash with `ocgcolorlinks`, `titlesec` or pdfTeX, so check a test build with `pdfinfo`) or
  restore an HTML CV.
- Dark theme: `style.css` follows `prefers-color-scheme` unless `data-theme` is set on `<html>`, so the two
  dark variable blocks there must stay identical. Dark grey cells (base01) sit between black lines (base00), so
  the grid stays drawn without light lines glaring on black.
- Switches: `layout.js` toggles `data-layout="plain"` and `data-theme="dark"|"light"` on `<html>`, remembers each
  choice in `localStorage` and applies it before first paint. On the home page the buttons (`aria-pressed`) sit
  in two grid cells under the nav, inside the `<header>`, and follow the nav links in the tab order. Switched on,
  a cell becomes a colour field (yellow for plain, blue for dark) and its square fills in. Without JavaScript
  the buttons stay hidden and the cells are empty white rectangles. Markdown pages set `data-layout-fixed`, so
  they stay plain whatever was saved, and show only the theme switch.
- Plain layout: in `style.css` the `[data-layout="plain"]` rules turn the grid into one 44rem column in DOM
  order: no colour fields, sentence-case headings, larger text, and black rules between sections. The masthead
  is a small grid: the switches as a bar at the top right, then the name, the red/yellow/blue strip (drawn by
  `.masthead::after`) and the nav. Markdown pages put the switches first in the DOM to match. Keep both
  layouts, in both themes, in mind when editing the HTML or CSS.
- The home page grid has two sets of `grid-template-areas`: with and without the Writing row (`.has-writing`,
  set by `templates/index.html` when there are published posts). Change both when moving cells.
- The site's only JavaScript is `layout.js`, which `script-src 'self'` covers. Otherwise the CSP in
  `static/_headers` allows only the scripts Cloudflare injects: same-origin `/cdn-cgi/` scripts such as email
  obfuscation, the Web Analytics beacon, and the inline bot-detection script, which carries a fixed nonce that
  Cloudflare copies from the header. Inline styles stay blocked, so keep all CSS in `style.css`, add no
  `style=""` attributes or `<style>` blocks, and keep Zola's highlighting on `style = "class"`.
- Deliberately left out: the phone number, the photo, the referees and supervisor names. Marks appear only in
  the CV PDF. Contact is `sl2110@cantab.ac.uk`.
