{ pkgs, ... }: {
  imports = [
    ../shared/dev.nix
    ../shared/git.nix
    ../shared/kitty.nix
    ../shared/shell.nix
    ./neovim.nix
  ];

  programs.fastfetch.enable = true;

  home.packages = with pkgs; [
    obsidian
    # Sets up the bare-clone-plus-worktrees layout described in AGENTS.md.
    (writeShellApplication {
      name = "clone-bare";
      runtimeInputs = [ git ];
      text = builtins.readFile ./scripts/clone-bare.sh;
    })
  ];

  # Home Manager's equivalent of system.stateVersion. Never change it.
  home.stateVersion = "26.05";
}
