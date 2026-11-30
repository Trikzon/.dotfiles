{ inputs, ... }: {
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-apple-silicon.nixosModules.apple-silicon-support
    ../../modules/nixos/base.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/dev-tools.nix
    ../../modules/nixos/greeter.nix
    ../../modules/nixos/home-manager.nix
    ../../modules/nixos/nix.nix
    ../../users/dion.nix
  ];

  networking.hostName = "arial";

  # Set explicitly: the module warns when this is left to its default.
  hardware.asahi.enable = true;

  # Runs on the UEFI that U-Boot provides. The Asahi installer's ESP is only
  # ~500 MB, so cap the number of generations kept.
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };

  # nixos-apple-silicon recommends iwd: wpa_supplicant lacks WPA3 on Apple's
  # Broadcom Wi-Fi.
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
  };

  # Noctalia reads battery status and the keyboard backlight through it.
  services.upower.enable = true;

  # First NixOS release installed on this machine. Never change it; it is not
  # the version you are running. See `man configuration.nix`.
  system.stateVersion = "26.05";
}
