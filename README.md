# samtee.uk — personal site

Zola static site for Sam Larcombe Tee (MSci Physics, Cambridge).
Deploys to **https://samtee.uk** via Cloudflare Pages.

## Local build

```sh
nix develop -c zola serve      # live preview
nix develop -c zola build      # outputs to public/
```

`static/cv.pdf` is the downloadable CV, built from `cv.tex`: the public variant of the
base CV, with no phone number or referee contact details. Rebuild with
`nix develop -c latexmk -pdf -outdir="$TMPDIR/cv" cv.tex` and copy the PDF into `static/`.
`static/_headers` forces it to download with a proper filename on Cloudflare.

## Automatic Deployment

Forgejo repo has a push mirror to GitHub which then deploys the page to 
cloudflare pages

This branch is archived and only ever deployed as a preview, at `archive-zola.samtee.pages.dev`. The Pages build
command runs `scripts/build.sh`, which installs the pinned Zola 0.20.0 (the version in `flake.lock`) and builds
for the preview's own URL.
