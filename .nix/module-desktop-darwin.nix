# The mac desktop below the apps, what module-desktop-linux.nix is
# on NixOS: the system-level knobs of the session. The session itself
# (yabai, skhd, karabiner) is packages and casks plus dotfiles.
{ lib, pkgs, ... }:

let
  # Single TTFs straight from upstream repos at pinned commits, for
  # families nixpkgs lacks or only ships in bulk:
  # - `google-fonts.override` downloads all of google/fonts (GBs,
  #   never cached), and its pin predates Google Sans
  # - `noto-fonts` is ~200 families; `noto-fonts.override` subsets
  #   it but fetches its 2 GiB source on every nixpkgs bump
  googleFontsRepo = {
    repo = "google/fonts";
    rev = "4662aa00aa3cbe69de11428b65ead922c2ab9683";
  };
  notoFontsRepo = {
    repo = "notofonts/notofonts.github.io";
    rev = "265bd13935d6ceead9fd47043e435612dccb7efa";
  };

  # `file` is upstream's path in the repo; installed without the
  # `[axes]` part, which store paths don't allow.
  pinnedFontFiles = [
    {
      source = googleFontsRepo;
      file = "ofl/fraunces/Fraunces[SOFT,WONK,opsz,wght].ttf";
      hash = "sha256-F3/2wPFOVVCjxiQkfNEYlhHU62XQALFJRMY9lnlYq7s=";
    }
    {
      source = googleFontsRepo;
      file = "ofl/fraunces/Fraunces-Italic[SOFT,WONK,opsz,wght].ttf";
      hash = "sha256-skRIxDcC+sTuhWeB1GGg37qNjllLbo4ZAjS3X+0sDgE=";
    }
    {
      source = googleFontsRepo;
      file = "ofl/robotoflex/RobotoFlex[GRAD,opsz,slnt,wdth,wght].ttf";
      hash = "sha256-m1I/fYJZPfAQcXOEnruMgXRxod9LT7LDy/QM/YEMgoE=";
    }
    {
      source = googleFontsRepo;
      file = "ofl/googlesans/GoogleSans[GRAD,opsz,wght].ttf";
      hash = "sha256-0Kh9g1qUS4tA0OgqVlG7WauXuTairu1ZRutX57KjqQo=";
    }
    {
      source = googleFontsRepo;
      file = "ofl/googlesans/GoogleSans-Italic[GRAD,opsz,wght].ttf";
      hash = "sha256-tmYqvSExytGySHUBSafytkT4cevMmvf+TNETXNKQttE=";
    }

    # Latin, Cyrillic, Greek. Other scripts fall back to macOS's own.
    {
      source = notoFontsRepo;
      file = "fonts/NotoSans/unhinted/variable-ttf/NotoSans[wdth,wght].ttf";
      hash = "sha256-URzAS0Qv/MOyTWXCzHgL3/r0grILoK69yPJ7NwF/8PU=";
    }
    {
      source = notoFontsRepo;
      file = "fonts/NotoSans/unhinted/variable-ttf/NotoSans-Italic[wdth,wght].ttf";
      hash = "sha256-DJx2IDgdcQrBYmmx8XVvnuBfpMO/cpP/BO9nI/zdvp8=";
    }
    {
      source = notoFontsRepo;
      file = "fonts/NotoSerif/unhinted/variable-ttf/NotoSerif[wdth,wght].ttf";
      hash = "sha256-iRiAmIL/5h6zK68/SzQg/abAIvIhmxsCcnVdcOyrx94=";
    }
    {
      source = notoFontsRepo;
      file = "fonts/NotoSerif/unhinted/variable-ttf/NotoSerif-Italic[wdth,wght].ttf";
      hash = "sha256-5cOt5bWbOvjEjCSRVYDKuZ8IO9coqBw0N0H8CaDHbJ8=";
    }
  ];

  # "ofl/fraunces/Fraunces-Italic[...].ttf" -> "Fraunces-Italic.ttf"
  fontName = file:
    lib.head (lib.splitString "[" (baseNameOf file)) + ".ttf";

  fetchPinnedFont = { source, file, hash }:
    let
      dir = dirOf file;
      base = lib.strings.escapeURL (baseNameOf file);
    in
    pkgs.fetchurl {
      name = fontName file;
      url = "https://raw.githubusercontent.com/"
        + "${source.repo}/${source.rev}/${dir}/${base}";
      inherit hash;
    };

  pinnedFonts = pkgs.runCommand "fonts-pinned" { } (
    lib.concatMapStrings (font: ''
      install -m 444 -D ${fetchPinnedFont font} \
        $out/share/fonts/truetype/${fontName font.file}
    '') pinnedFontFiles
  );
in
{
  system.defaults.NSGlobalDomain = {
    # Move windows by holding Control+Command and dragging anywhere.
    NSWindowShouldDragOnGesture = true;
    # No alternative characters on hold.
    ApplePressAndHoldEnabled = false;

    # Show every file extension, in Finder and in open/save dialogs.
    AppleShowAllExtensions = true;

    # Fastest key repeat and shortest delay that System Settings
    # offers. Lower is faster; takes effect after logging out.
    KeyRepeat = 2;
    InitialKeyRepeat = 15;
  };

  # ==========================================================
  #                           Dock
  # ==========================================================

  system.defaults.dock = {
    # Hide until the cursor reaches the screen edge.
    autohide = true;
    # No "recent apps" section after the pinned ones.
    show-recents = false;
    # Group windows by app in Mission Control.
    expose-group-apps = true;
    # Icons at 50 px, growing to 80 px under the cursor.
    magnification = true;
    tilesize = 50;
    largesize = 80;
  };

  # ==========================================================
  #                          Finder
  # ==========================================================

  system.defaults.finder = {
    # Show dotfiles; ⇧⌘. still toggles them.
    AppleShowAllFiles = true;
    # New windows open in list view.
    FXPreferredViewStyle = "Nlsv";
    # Folder path and status bar at the bottom of the window.
    ShowPathbar = true;
    ShowStatusBar = true;
    # Folders before files when sorting by name.
    _FXSortFoldersFirst = true;
    # Search the current folder, not the whole Mac.
    FXDefaultSearchScope = "SCcf";
    # Show the internal disk on the Desktop.
    ShowHardDrivesOnDesktop = true;
  };

  # ==========================================================
  #                       Input sources
  # ==========================================================

  # nix-darwin has no layout option, so write HIToolbox directly.
  # Layouts added in System Settings get replaced on the next
  # switch. IDs are what macOS itself writes when enabling them.
  system.defaults.CustomUserPreferences."com.apple.HIToolbox" = {
    AppleEnabledInputSources =
      map (layout: layout // { InputSourceKind = "Keyboard Layout"; }) [
        {
          "KeyboardLayout ID" = 252;
          "KeyboardLayout Name" = "ABC";
        }
        {
          # Shown as "Ukrainian" in System Settings.
          "KeyboardLayout ID" = -2354;
          "KeyboardLayout Name" = "Ukrainian-PC";
        }
        {
          # Shown as "Russian – PC".
          "KeyboardLayout ID" = 19458;
          "KeyboardLayout Name" = "RussianWin";
        }
      ]
      ++ [
        # Stock Emoji & Symbols viewer entry; keep the input menu item.
        {
          "Bundle ID" = "com.apple.CharacterPaletteIM";
          InputSourceKind = "Non Keyboard Input Method";
        }
      ];
  };

  # ==========================================================
  #                           Fonts
  # ==========================================================

  # Installed into /Library/Fonts/Nix Fonts.
  fonts.packages = with pkgs; [
    # sans
    inter
    source-sans # Source Sans 3
    jost
    geist-font # Geist + Geist Mono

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

    # Fraunces, Roboto Flex, Google Sans, Noto Sans + Serif
    pinnedFonts
  ];

  # Keep Touch ID available inside long-running tmux sessions.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };
}
