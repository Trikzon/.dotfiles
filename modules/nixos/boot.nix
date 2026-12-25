# Boot loader, kernel, and boot splash.
{ pkgs, ... }: {
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "max";
        # /boot is only 500 MB, so cap the number of generations kept.
        configurationLimit = 5;
        # Windows has its own ESP on another disk, so systemd-boot can't detect it.
        windows."11".efiDeviceHandle = "HD1f65535a1";
      };
      efi.canTouchEfiVariables = true;
    };

    kernelPackages = pkgs.linuxPackages_latest;

    plymouth.enable = true;

    # Silent boot that hides kernel/udev/systemd output (Press Esc to show).
    consoleLogLevel = 3;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];
  };
}
