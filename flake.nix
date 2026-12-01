{
  description = "samtee.uk: static personal site for Sam Larcombe Tee";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
    forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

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
      # The deployable site: exactly the contents of ./public.
      site = pkgs.runCommand "samtee-uk-site" {} "cp -r ${./public} $out";

      # What `nix run .` serves: the site with the preview favicon (the same grid in negative) swapped in,
      # so a local tab can't be mistaken for samtee.uk.
      preview = pkgs.runCommand "samtee-uk-preview" {} ''
        cp -r ${./public} $out
        chmod -R u+w $out
        cp ${./assets/favicon-preview.svg} $out/favicon.svg
      '';

      # The public CV (no references, no phone number), built from cv/cv.tex.
      cv-pdf = pkgs.runCommand "samtee-uk-cv" {nativeBuildInputs = [(texFor pkgs)];} ''
        cp ${./cv/cv.tex} cv.tex
        export HOME=$TMPDIR
        latexmk -pdf -interaction=nonstopmode -halt-on-error cv.tex
        mkdir -p $out
        cp cv.pdf $out/Sam-Larcombe-Tee-CV.pdf
      '';

      # `nix run .#cv` rebuilds the CV and copies it into public/, which is what gets deployed.
      cv = pkgs.writeShellApplication {
        name = "samtee-uk-cv";
        text = ''
          install -m 644 ${cv-pdf}/Sam-Larcombe-Tee-CV.pdf public/Sam-Larcombe-Tee-CV.pdf
          echo "Wrote public/Sam-Larcombe-Tee-CV.pdf"
        '';
      };

      # `nix run .#icons` renders the PNGs in public/ from their SVG sources with resvg,
      # using Inter from nixpkgs (not system fonts) so the output is reproducible.
      icons = pkgs.writeShellApplication {
        name = "samtee-uk-icons";
        runtimeInputs = [pkgs.resvg];
        text = ''
          fonts=(--skip-system-fonts --use-font-file ${pkgs.inter}/share/fonts/truetype/Inter.ttc)
          resvg "''${fonts[@]}" -w 180 -h 180 public/favicon.svg public/apple-touch-icon.png
          resvg "''${fonts[@]}" -w 1200 -h 630 assets/social-preview.svg public/social-preview.png
          echo "Wrote public/apple-touch-icon.png and public/social-preview.png"
        '';
      };

      # `nix run .` serves the site locally.
      serve = pkgs.writeShellApplication {
        name = "samtee-uk-serve";
        runtimeInputs = [pkgs.python3];
        text = ''
          port="''${PORT:-8000}"
          echo "Serving a preview of samtee.uk on http://127.0.0.1:$port/ (with the preview favicon)"
          exec python3 -m http.server "$port" --bind 127.0.0.1 --directory ${preview}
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
    });

    devShells = forAll (pkgs: {
      default = pkgs.mkShell {packages = [pkgs.python3 pkgs.alejandra pkgs.resvg (texFor pkgs)];};
    });

    formatter = forAll (pkgs: pkgs.alejandra);
  };
}
