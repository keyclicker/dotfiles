# The mac desktop below the apps, what module-desktop-linux.nix is
# on NixOS: the system-level knobs of the session. The session itself
# (yabai, skhd, karabiner) is packages and casks plus dotfiles.
{ lib, pkgs, ... }:

let
  # Families nixpkgs doesn't package on their own, straight from
  # google/fonts at one commit. Not `google-fonts.override`: that
  # downloads the whole repo (GBs, never in the binary cache), and
  # its pin predates Google Sans.
  googleFontsRev = "4662aa00aa3cbe69de11428b65ead922c2ab9683";

  # `file` is upstream's name under ofl/; installed without the
  # `[axes]` part, which store paths don't allow.
  googleFontFiles = [
    {
      file = "fraunces/Fraunces[SOFT,WONK,opsz,wght].ttf";
      hash = "sha256-F3/2wPFOVVCjxiQkfNEYlhHU62XQALFJRMY9lnlYq7s=";
    }
    {
      file = "fraunces/Fraunces-Italic[SOFT,WONK,opsz,wght].ttf";
      hash = "sha256-skRIxDcC+sTuhWeB1GGg37qNjllLbo4ZAjS3X+0sDgE=";
    }
    {
      file = "robotoflex/RobotoFlex[GRAD,opsz,slnt,wdth,wght].ttf";
      hash = "sha256-m1I/fYJZPfAQcXOEnruMgXRxod9LT7LDy/QM/YEMgoE=";
    }
    {
      file = "googlesans/GoogleSans[GRAD,opsz,wght].ttf";
      hash = "sha256-0Kh9g1qUS4tA0OgqVlG7WauXuTairu1ZRutX57KjqQo=";
    }
    {
      file = "googlesans/GoogleSans-Italic[GRAD,opsz,wght].ttf";
      hash = "sha256-tmYqvSExytGySHUBSafytkT4cevMmvf+TNETXNKQttE=";
    }
  ];

  # "fraunces/Fraunces-Italic[...].ttf" -> "Fraunces-Italic.ttf"
  fontName = file:
    lib.head (lib.splitString "[" (baseNameOf file)) + ".ttf";

  fetchGoogleFont = { file, hash }:
    let
      dir = dirOf file;
      base = lib.strings.escapeURL (baseNameOf file);
    in
    pkgs.fetchurl {
      name = fontName file;
      url = "https://raw.githubusercontent.com/google/fonts/"
        + "${googleFontsRev}/ofl/${dir}/${base}";
      inherit hash;
    };

  googleFonts = pkgs.runCommand "google-fonts-picked" { } (
    lib.concatMapStrings (font: ''
      install -m 444 -D ${fetchGoogleFont font} \
        $out/share/fonts/truetype/${fontName font.file}
    '') googleFontFiles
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
    noto-fonts # Noto Sans (+ the rest of Noto)
    ibm-plex # IBM Plex Sans + Serif + Mono
    source-sans # Source Sans 3
    jost
    geist-font # Geist + Geist Mono

    # serif
    source-serif # Source Serif 4
    literata
    eb-garamond

    # mono
    jetbrains-mono

    # Fraunces, Roboto Flex, Google Sans
    googleFonts
  ];

  # Keep Touch ID available inside long-running tmux sessions.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };
}
