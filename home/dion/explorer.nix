# dion's home config on explorer only: the storage drive, games, and heavier apps.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/apps.nix
    ./retroarch.nix
  ];

  services.syncthing = {
    enable = true;
    settings = {
      devices.Thor.id = "7255NBD-MNUGNGO-GERV4NE-NE26IRK-J26RUIS-HSU3J6X-YYIP545-3M4EAQO";
      # Real paths: ~/Documents is a symlink and Syncthing dislikes symlinked roots.
      folders = {
        "/mnt/storage/Documents/Emulation/Configs" = {
          id = "emulation-configs";
          devices = [ "Thor" ];
        };
        "/mnt/storage/Documents/Emulation/Games" = {
          id = "emulation-games";
          devices = [ "Thor" ];
        };
      };
    };
  };

  home.packages = with pkgs; [
    chromium
    dnsutils
    ffmpeg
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
    proton-vpn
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
    yq-go
  ];

  home.file = {
    "Storage".source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage";
  }
  // lib.genAttrs [ "Applications" "Documents" "Music" "Pictures" "Videos" ] (name: {
    source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage/${name}";
  });
}
