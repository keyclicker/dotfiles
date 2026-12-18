# GUI apps on the mac, as homebrew casks (self-updating, signed,
# what the apps' own installers would put in /Applications), plus
# selected packages from nixpkgs. module-apps-linux.nix is the
# same set for the NixOS desktop.
{ pkgs, ... }:

{
  homebrew = {
    enable = true;
    casks = [
      "brave-browser"
      "google-chrome"

      "handy"
      "mos"
      "linearmouse"
      "logi-options+"
      "monitorcontrol"
      "karabiner-elements"

      "ghostty"
      "github"
      "visual-studio-code"

      "chatgpt"
      "claude"
      "t3-code"
      "t3-code@nightly"
      # "muse" # cask disabled 2026-10-01: needs a signed download URL

      "postico"
      "postman"

      "wifiman"
      "tailscale-app"
      "raspberry-pi-imager"
      "utm"

      "spotify"
      "prismlauncher"
      "steam"
      "pcsx2"
      "retroarch-metal"
      # "duckstation" # no cask (unsigned) and removed from nixpkgs;
      #               # install from GitHub Releases

      "obs"
      "grandperspective"
      "blender"
      "freecad"
      "adobe-creative-cloud"

      "obsidian"
      "discord"
      "telegram"
      "puremac"
      "mactex-no-gui"

      # To test:
      "moonlight"
      "cmux"
      "macshot"
    ];
  };

  # Packages managed by Nix on macOS.
  environment.systemPackages = with pkgs; [
    # Desktop apps
    dosbox-staging
    imhex
    mpv
    qbittorrent
    xld

    # Containers
    docker
    docker-buildx
    colima

    # Workspace
    skhd

    # Encryption
    pinentry_mac
  ];
}
