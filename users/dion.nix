{ pkgs, ... }: {
  users.users.dion = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" ];
    # arial's key.
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOuVBRXIFqOckLwVjPWxvvdvA+uMbDq4yomFBbPUS/t1"
    ];
  };

  home-manager.users.dion = ../home/dion;
}
