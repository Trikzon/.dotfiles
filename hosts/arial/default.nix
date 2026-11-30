{ ... }: {
  imports = [
    ../../modules/shared/dev-tools.nix
    ../../modules/shared/home-manager.nix
    ../../modules/shared/nix.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  networking.hostName = "arial";

  # The account already exists in macOS; nix-darwin only needs its home for
  # Home Manager, and options it applies per user go to the primary user.
  users.users.dion.home = "/Users/dion";
  system.primaryUser = "dion";
  home-manager.users.dion.imports = [
    ../../home/dion
    ../../home/dion/arial.nix
  ];

  # Same as on NixOS, but nix-darwin's default schedule is already weekly.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  # nix-darwin's equivalent of system.stateVersion: the release this machine
  # started on. Never change it.
  system.stateVersion = 7;
}
