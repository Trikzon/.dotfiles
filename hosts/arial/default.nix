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

  system.defaults = {
    dock = {
      autohide = true;
      orientation = "bottom";
      tilesize = 37;
      magnification = true;
      largesize = 32;
    };

    WindowManager.EnableTiledWindowMargins = false;

    finder = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv";
    };

    NSGlobalDomain = {
      AppleICUForce24HourTime = true;

      # The fastest rates System Settings' sliders allow.
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      # Holding a key repeats it (e.g. hjkl in Neovim) instead of showing accents.
      ApplePressAndHoldEnabled = false;

      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
    };

    trackpad.Clicking = true;

    # No named nix-darwin option; this is Passwords' "Delete After Use" for codes.
    CustomUserPreferences."com.apple.onetimepasscodes".DeleteVerificationCodes = false;
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  # nix-darwin's equivalent of system.stateVersion: the release this machine
  # started on. Never change it.
  system.stateVersion = 7;
}
