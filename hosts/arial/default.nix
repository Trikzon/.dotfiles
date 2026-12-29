{ config, ... }: {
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
    ../../home/dion/orion.nix
    # Until the display is repaired (TODO.md).
    ../../home/dion/screencap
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
      show-recents = false;
      persistent-apps = [
        "/Users/dion/Applications/Home Manager Apps/kitty.app"
        "/Applications/Orion.app"
        "/System/Applications/System Settings.app"
      ];
      persistent-others = [
        {
          folder = {
            path = "/Users/dion/Downloads";
            arrangement = "date-added";
            showas = "fan";
          };
        }
      ];
    };

    WindowManager.EnableTiledWindowMargins = false;

    # Already macOS's default, but OmniWM requires it. Takes effect after logging out.
    spaces.spans-displays = false;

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
    # Finder's "Open folders in tabs instead of new windows"; also no named option.
    CustomUserPreferences."com.apple.finder".FinderSpawnTab = false;
  };

  # Homebrew itself is installed by hand (brew.sh); nix-darwin only runs `brew bundle`.
  homebrew = {
    enable = true;
    # Removes casks and formulae that aren't listed here.
    onActivation.cleanup = "uninstall";
    # Updates itself; Homebrew leaves auto-updating casks alone.
    casks = [
      "orion"
      "tailscale-app"
    ];
    # From the App Store, not a cask: Touch ID unlock only works in the App Store build.
    masApps.Bitwarden = 1352778147;
    # brew bundle installs mas for masApps, but cleanup would remove it unless listed.
    brews = [ "mas" ];
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  # niri's Mod+T/E: a new kitty or Finder window on every press. OmniWM
  # (home/dion/arial.nix) has the other binds, but can only focus a running app.
  # kitty's full path: skhd's launchd PATH has a literal $USER, so it can't find it.
  services.skhd = {
    enable = true;
    skhdConfig = ''
      alt - t : ${config.home-manager.users.dion.programs.kitty.package}/bin/kitty --single-instance --directory ~
      alt - e : /usr/bin/osascript -e 'tell application "Finder"' -e 'make new Finder window to home' -e 'activate' -e 'end tell'
    '';
  };

  # nix-darwin's equivalent of system.stateVersion: the release this machine
  # started on. Never change it.
  system.stateVersion = 7;
}
