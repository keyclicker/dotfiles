# Fonts on the mac: nixpkgs packages, overrides that trim the big
# families, and a few font dirs fetched from upstream repos.
{ pkgs, ... }:

let
  # Install every TTF in `dirs` of a GitHub repo at `rev`. Sparse
  # checkout: only those dirs are downloaded, not the whole repo.
  fontsFromRepo = { name, owner, repo, rev, hash, dirs }:
    let
      src = pkgs.fetchFromGitHub {
        inherit owner repo rev hash;
        sparseCheckout = dirs;
      };
    in
    pkgs.runCommand name { } ''
      for dir in ${toString dirs}; do
        install -m 444 -Dt $out/share/fonts/truetype ${src}/$dir/*.ttf
      done
    '';

  # Not in nixpkgs on their own: `google-fonts.override` pulls a
  # ~1.2 GB source whose pin lacks Google Sans, and `pkgs.fraunces`
  # ships 200+ static duplicates of the variable font.
  googleFonts = fontsFromRepo {
    name = "google-fonts-picked";
    owner = "google";
    repo = "fonts";
    rev = "4662aa00aa3cbe69de11428b65ead922c2ab9683";
    hash = "sha256-MDYuEey+9blvwKQfVKbpPO6uKiAyN0KM/ihW/7ECtsM=";
    dirs = [ "ofl/fraunces" "ofl/googlesans" ];
  };

  # Noto Sans + Serif: Latin, Cyrillic, Greek. Other scripts fall
  # back to macOS's own. `noto-fonts` is ~200 families, and its
  # `variants` override pulls a 750 MB source.
  notoFonts = fontsFromRepo {
    name = "noto-fonts-picked";
    owner = "notofonts";
    repo = "notofonts.github.io";
    rev = "265bd13935d6ceead9fd47043e435612dccb7efa";
    hash = "sha256-wRFG68H6yJQPEyU+nSArl85P+K7/jyDUNWzhdkr8v+U=";
    dirs = [
      "fonts/NotoSans/unhinted/variable-ttf"
      "fonts/NotoSerif/unhinted/variable-ttf"
    ];
  };
in
{
  # Installed into /Library/Fonts/Nix Fonts.
  fonts.packages = with pkgs; [
    # sans
    inter
    source-sans # Source Sans 3
    jost
    geist-font # Geist + Geist Mono
    roboto-flex

    # serif
    source-serif # Source Serif 4
    literata
    eb-garamond

    # mono
    jetbrains-mono
    nerd-fonts.jetbrains-mono # same glyphs plus terminal/prompt icons

    # Plex without the per-script families (Arabic, CJK, Thai, ...),
    # Math, and the `* Var` duplicates of Sans/Serif/Mono
    (ibm-plex.override {
      families = [ "sans" "sans-condensed" "serif" "mono" ];
    })

    # Fraunces, Google Sans
    googleFonts

    notoFonts
  ];
}
