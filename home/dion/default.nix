{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/desktop.nix
    ../shared/dev.nix
    ../shared/git.nix
    ../shared/librewolf.nix
    ../shared/shell.nix
    ./neovim.nix
  ];

  # Pre-approves every .envrc under the project, so new worktrees don't each
  # need `direnv allow`.
  programs.direnv.config.whitelist.prefix = [ "/home/dion/Projects/dashboard" ];

  programs.fastfetch.enable = true;

  home.packages = with pkgs; [
    # Clipboard CLI (wl-copy/wl-paste) that terminal tools look for on Wayland.
    wl-clipboard
    # Sets up the bare-clone-plus-worktrees layout described in AGENTS.md.
    (writeShellApplication {
      name = "clone-bare";
      runtimeInputs = [ git ];
      text = builtins.readFile ./scripts/clone-bare.sh;
    })
    # nixos-rebuild and sudo come from the system: sudo must be the setuid
    # wrapper, not a store copy.
    (writeShellApplication {
      name = "nixos-upgrade";
      runtimeInputs = [
        git
        nix
      ];
      text = builtins.readFile ./scripts/nixos-upgrade.sh;
    })
  ];

  # Symlinked to the working tree instead of copied into the Nix store, so
  # edits to config.kdl apply (niri live-reloads) without a rebuild.
  xdg.configFile."niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/home/dion/niri/config.kdl";

  # Home Manager's equivalent of system.stateVersion. Never change it.
  home.stateVersion = "26.05";
}
