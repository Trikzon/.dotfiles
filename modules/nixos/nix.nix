# Nix store maintenance; settings shared with nix-darwin are in ../shared/nix.nix.
{ ... }: {
  imports = [ ../shared/nix.nix ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.optimise.automatic = true;
}
