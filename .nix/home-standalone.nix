# Foreign (non-NixOS) Linux hosts: the distro owns the system and the
# machine is managed imperatively (apt, npm, ...). Nix only links the
# dotfiles and adds the tools they call or need newer than a distro
# ships, plus the system monitors. Everything else is the distro's
# job.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Multi-user installer's shell hook (install.sh installs with --daemon)
  nixDaemonProfile = "/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh";

  # Same bins, in the order the hook prepends them
  nixBins = [
    "${config.home.profileDirectory}/bin"
    "/nix/var/nix/profiles/default/bin"
  ];
in
{
  imports = [ ./home-dotfiles.nix ];

  # ======================================================
  #            Nix on PATH outside interactive shells
  # ======================================================

  # The installer hooks only interactive shells (/etc/zshrc,
  # /etc/bashrc), so `ssh host cmd` and `zsh -c` missed nix bins.
  # .zshenv sources hm-session-vars.sh in every zsh; the hook's own
  # guard makes /etc/zshrc a no-op afterwards.
  home.sessionVariablesExtra = ''
    if [ -e ${nixDaemonProfile} ]; then
      . ${nixDaemonProfile}
    fi
  '';

  # User units (linger starts them before any shell): same PATH as zsh.
  # Not systemd.user.sessionVariables: environment.d applies files by
  # name, and Ubuntu's 99-environment.conf (/etc/environment) resets
  # PATH after home-manager's 10-home-manager.conf.
  xdg.configFile."environment.d/999-nix-path.conf".text = ''
    PATH=${lib.concatStringsSep ":" (nixBins ++ config.home.sessionPath)}:$PATH
  '';

  home.packages = with pkgs; [
    # Workspace: configs assume current releases
    zsh
    tmux
    neovim
    tree-sitter # nvim

    # Called by the zsh, git and tmux configs
    fzf # `fzf --zsh` needs >= 0.48
    carapace

    # nvim pickers and agents; Ubuntu ships `fd` as `fdfind`
    ripgrep
    fd

    # System monitors
    htop
    btop-rocm # plain btop can't dlopen librocm_smi64: no AMD GPU

    # GitHub CLI: distro builds lag behind GitHub's API
    gh

    # Terminfo for terminals the distro's ncurses doesn't know yet;
    # picked up via TERMINFO_DIRS exported in .zshenv.
    ghostty.terminfo

    # Icons only (no letters), a fallback after the text font: the
    # bar's volume and clock icons. NixOS gets them from its own
    # nerd-fonts.jetbrains-mono.
    nerd-fonts.symbols-only

    # The serif default (see .config/fontconfig); Inter comes from the
    # distro (fonts-inter)
    source-serif

    # The bar's status text (i3bar on i3, swaybar on sway)
    i3status-rust

    # New windows split along the focused window's longer side (i3, sway)
    autotiling
  ];

  # Let fontconfig find fonts in the nix profile
  fonts.fontconfig.enable = true;

  # No "N unread news items" after every switch: it pops up as a
  # desktop notification
  news.display = "silent";

  # User-level equivalent of the nix settings in module-core.nix
  # (whose nix.* options are system-scoped and don't apply here).
  nix = {
    # Only used to render and check ~/.config/nix/nix.conf, not
    # installed: the daemon's nix stays the one on PATH.
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # The distro manages its own system, but nothing there collects
    # the nix store, so this timer is the only gc these hosts get.
    # A user timer needs the user's systemd instance up: install.sh
    # enables linger so it runs from boot, not from the first login.
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  # Standalone home-manager manages itself.
  programs.home-manager.enable = true;
}
