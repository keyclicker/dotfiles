# The X11 desktop of a foreign-Linux home (agentu: Xubuntu with i3):
# what the dotfiles' i3, bar and font configs call that the distro
# doesn't ship or ships too old. Not part of home-standalone.nix, which
# also serves headless hosts (the Pi, the VPS): a desktop host imports
# it from its machine-local ~/.config/dots/local.nix (flake.nix,
# homeLocalModules):
#
#   { imports = [ /path/to/dotfiles/.nix/home-desktop-standalone.nix ]; }
#
# The NixOS desktop has its own (module-desktop-linux.nix): fonts
# there, and a sway with waybar for now.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # The bar's status text (i3bar on i3, swaybar on sway)
    i3status-rust

    # New windows split along the focused window's longer side
    autotiling

    # Icons only (no letters), a fallback after the text font: the
    # bar's keyboard and speaker icons
    nerd-fonts.symbols-only

    # The serif default (see .config/fontconfig); Inter comes from the
    # distro (fonts-inter)
    source-serif

    # Draw on the screen (arrows, circles) to point at things
    gromit-mpx
  ];

  # Let fontconfig find fonts in the nix profile
  fonts.fontconfig.enable = true;
}
