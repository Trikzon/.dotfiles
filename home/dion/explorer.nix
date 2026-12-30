# dion's home config on explorer only: the niri desktop, storage drive, games, and apps.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/apps.nix
    ../shared/desktop.nix
    ../shared/librewolf.nix
    ./retroarch.nix
  ];

  # Pre-approves every .envrc under the project, so new worktrees don't each
  # need `direnv allow`.
  programs.direnv.config.whitelist.prefix = [ "/home/dion/Projects/dashboard" ];

  # Symlinked to the working tree instead of copied into the Nix store, so
  # edits to config.kdl apply (niri live-reloads) without a rebuild.
  xdg.configFile."niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/home/dion/niri/config.kdl";

  services.syncthing = {
    enable = true;
    settings = {
      # Tailscale only: no discovery, relays or NAT traversal, so peers are
      # reached solely at the addresses below.
      options = {
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
      };
      devices = {
        Thor = {
          id = "L6KCSAC-ORA2CCJ-YVNRCKZ-3HIFJJQ-A6KH47J-ZDWMXIB-XNN2TUZ-NOVN4QP";
          addresses = [ "tcp://100.71.200.115:22000" ];
        };
        arial = {
          id = "5D7QJVI-N5L2DCS-OKFDTVR-SCVXWXX-PA3VYDL-5ZWTUBE-3DXYUXJ-5ZLKAAX";
          addresses = [ "tcp://100.68.192.43:22000" ];
        };
      };
      # Real paths: ~/Documents is a symlink and Syncthing dislikes symlinked roots.
      folders = {
        "/mnt/storage/Applications/RetroArch" = {
          id = "retroarch";
          devices = [ "Thor" ];
        };
        # The Obsidian vault.
        "/mnt/storage/Documents/Notes" = {
          id = "notes";
          devices = [ "arial" ];
          versioning.type = "staggered";
        };
      };
    };
  };

  home.packages = with pkgs; [
    chromium
    dnsutils
    ffmpeg
    google-cloud-sdk
    nicotine-plus
    # Read the keys kept with the other BIOS files instead of ~/.switch.
    (nsz.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace nsz/nut/Keys.py --replace-fail \
          'joinpath(".switch", "prod.keys")' \
          'joinpath("Applications/RetroArch/BIOS/switch/prod.keys")'
      '';
    }))
    openssl
    pandoc
    poppler-utils
    # Java's AWT needs these, and the wrapper doesn't include them. Without
    # them, GTNH's FalsePatternLib crashes when it opens its download window.
    (prismlauncher.override {
      additionalLibs = [
        fontconfig
        freetype
        libxi
        libxrender
        libxtst
        zlib
        # SDL needs it for native Wayland (GTNH sets SDL_VIDEO_DRIVER=wayland).
        libxkbcommon
      ];
    })
    unstable.proton-vpn
    (python3.withPackages (ps: [
      ps.pypdf
      ps.openpyxl
    ]))
    qpdf
    satdump
    shellcheck
    sqlite
    _7zz
    # SatDump's Open/Save buttons run zenity from PATH; the package doesn't bring it.
    zenity
    tree
    unityhub
    uv
    # Clipboard CLI (wl-copy/wl-paste) that terminal tools look for on Wayland.
    wl-clipboard
    yq-go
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

  home.file = {
    "Storage".source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage";
  }
  // lib.genAttrs [ "Applications" "Documents" "Music" "Pictures" "Videos" ] (name: {
    source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage/${name}";
  });
}
