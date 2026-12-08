{
  description = "samtee.uk: static personal site for Sam Larcombe Tee";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
    forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

    # Archivo is not in nixpkgs: pinned to a google/fonts commit (version 2.001).
    archivoFor = pkgs: {
      font = pkgs.fetchurl {
        name = "archivo.ttf";
        url = "https://raw.githubusercontent.com/google/fonts/6c70c829f09ea345d3590406693220ea35c6553f/ofl/archivo/Archivo%5Bwdth%2Cwght%5D.ttf";
        hash = "sha256-DglKfTx8TCXPExDEswAU8drpMyIgscLIj0+plvCwUFM=";
      };
      licence = pkgs.fetchurl {
        name = "archivo-OFL.txt";
        url = "https://raw.githubusercontent.com/google/fonts/6c70c829f09ea345d3590406693220ea35c6553f/ofl/archivo/OFL.txt";
        hash = "sha256-EItOV8nHltPTjQQoyn7jneR62TGHMCcY2bLYhkubcWs=";
      };
    };

    texFor = pkgs:
      pkgs.texliveSmall.withPackages (ps:
        with ps; [
          latexmk
          titlesec
          enumitem
          ocgx2
        ]);
  in {
    packages = forAll (pkgs: rec {
      # The deployable site: `zola build` of the repo, without drafts, as Cloudflare builds main.
      site = pkgs.runCommand "samtee-uk-site" {nativeBuildInputs = [pkgs.zola];} ''
        cp -r ${./.} src
        chmod -R u+w src
        cd src
        zola build --output-dir $out
      '';

      # The public CV (no references, no phone number), built from cv/cv.tex.
      cv-pdf = pkgs.runCommand "samtee-uk-cv" {nativeBuildInputs = [(texFor pkgs)];} ''
        cp ${./cv/cv.tex} cv.tex
        export HOME=$TMPDIR
        latexmk -pdf -interaction=nonstopmode -halt-on-error cv.tex
        mkdir -p $out
        cp cv.pdf $out/Sam-Larcombe-Tee-CV.pdf
      '';

      # The web fonts, cut from their sources by scripts/fonts.py: Inter (body), Archivo expanded (display) and
      # Lilex (code), as WOFF2 subsets. File names carry the font version, because /fonts/* is cached as
      # immutable for a year (static/_headers): any change to a file must change its name.
      fonts = let
        archivo = archivoFor pkgs;
        lilexLicence = pkgs.fetchurl {
          name = "lilex-OFL.txt";
          url = "https://raw.githubusercontent.com/mishamyrt/Lilex/${pkgs.lilex.version}/OFL.txt";
          hash = "sha256-zDvZTPUfQBN+NT/JyghZ1U7AflnCCSJwtkoHI/SzQBE=";
        };
      in
        pkgs.runCommand "samtee-uk-fonts" {
          nativeBuildInputs = [(pkgs.python3.withPackages (p: [p.fonttools p.brotli]))];
        } ''
          python3 ${./scripts/fonts.py} \
            ${pkgs.inter}/share/fonts/truetype/InterVariable.ttf \
            ${archivo.font} \
            "${pkgs.lilex}/share/fonts/truetype/Lilex[wght].ttf" \
            cut
          mkdir -p $out
          cp cut/inter.woff2 $out/inter-${pkgs.inter.version}.woff2
          cp cut/archivo-expanded.woff2 $out/archivo-expanded-2.001.woff2
          cp cut/lilex.woff2 $out/lilex-${pkgs.lilex.version}.woff2
          cp ${archivo.licence} $out/Archivo-LICENSE.txt
          cp ${lilexLicence} $out/Lilex-LICENSE.txt
        '';

      # `nix run .#fonts` writes the cut fonts and their licences into static/fonts/.
      fonts-install = pkgs.writeShellApplication {
        name = "samtee-uk-fonts";
        text = ''
          if [ ! -f zola.toml ]; then
            echo "Run this from the root of the site repo." >&2
            exit 1
          fi
          install -m 644 ${fonts}/* static/fonts/
          echo "Wrote static/fonts/: update the file names in style.css and the templates if versions changed"
        '';
      };

      # `nix run .#cv` rebuilds the CV and copies it into static/, which Zola copies into the site.
      cv = pkgs.writeShellApplication {
        name = "samtee-uk-cv";
        text = ''
          install -m 644 ${cv-pdf}/Sam-Larcombe-Tee-CV.pdf static/Sam-Larcombe-Tee-CV.pdf
          echo "Wrote static/Sam-Larcombe-Tee-CV.pdf"
        '';
      };

      # `nix run .#icons` renders the PNGs in static/ from their SVG sources with resvg,
      # using Inter from nixpkgs (not system fonts) so the output is reproducible.
      icons = pkgs.writeShellApplication {
        name = "samtee-uk-icons";
        runtimeInputs = [pkgs.resvg];
        text = ''
          fonts=(--skip-system-fonts --use-font-file ${pkgs.inter}/share/fonts/truetype/Inter.ttc)
          resvg "''${fonts[@]}" -w 180 -h 180 static/favicon.svg static/apple-touch-icon.png
          resvg "''${fonts[@]}" -w 1200 -h 630 assets/social-preview.svg static/social-preview.png
          echo "Wrote static/apple-touch-icon.png and static/social-preview.png"
        '';
      };

      # `nix run .` serves the working tree with live reload, drafts included. Templates swap in the preview
      # favicon (the same grid in negative) under `zola serve`, so a local tab can't be mistaken for samtee.uk.
      serve = pkgs.writeShellApplication {
        name = "samtee-uk-serve";
        runtimeInputs = [pkgs.zola];
        text = ''
          if [ ! -f zola.toml ]; then
            echo "Run this from the root of the site repo." >&2
            exit 1
          fi
          # build outside the repo, so a build with drafts never lands in public/
          exec zola serve --drafts --port "''${PORT:-8000}" --output-dir "''${TMPDIR:-/tmp}/samtee-uk-serve" --force "$@"
        '';
      };

      default = serve;
    });

    apps = forAll (pkgs: let
      p = self.packages.${pkgs.stdenv.hostPlatform.system};
    in {
      default = {
        type = "app";
        program = "${p.serve}/bin/samtee-uk-serve";
      };
      cv = {
        type = "app";
        program = "${p.cv}/bin/samtee-uk-cv";
      };
      icons = {
        type = "app";
        program = "${p.icons}/bin/samtee-uk-icons";
      };
      fonts = {
        type = "app";
        program = "${p.fonts-install}/bin/samtee-uk-fonts";
      };
    });

    devShells = forAll (pkgs: {
      default = pkgs.mkShell {packages = [pkgs.zola pkgs.alejandra pkgs.resvg (texFor pkgs)];};
    });

    formatter = forAll (pkgs: pkgs.alejandra);
  };
}
