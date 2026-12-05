# Desktop apps for explorer's users, on top of the session basics in desktop.nix.
{ lib, pkgs, ... }: {
  # Not ~/Music: that is a symlink to this path, and scanners may skip a symlinked root.
  services.mpd = {
    enable = true;
    musicDirectory = "/mnt/storage/Music";
    playlistDirectory = "/mnt/storage/Music/Playlists";
    # Without an output, MPD guesses ALSA, which has no "PCM" mixer here, so volume fails.
    extraConfig = ''
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };
  programs.rmpc = {
    enable = true;
    config = ''
      (
        address: "127.0.0.1:6600",
      )
    '';
  };

  home.packages = with pkgs; [
    dashboard
    # Noctalia runs this to set external monitors' brightness over DDC/CI.
    ddcutil
    kid3
    libreoffice
    mpv
    # Bound to Mod+Shift+S in niri: the first press records an area, the second stops.
    (writeShellApplication {
      name = "record-area";
      runtimeInputs = [
        procps
        slurp
        wl-screenrec
      ];
      text = ''
        # SIGINT lets wl-screenrec finish writing the MP4.
        pkill -INT -x wl-screenrec && exit
        # Without the trailing newline, read fails and errexit stops the script.
        read -r x y w h < <(slurp -d -f $'%x %y %w %h\n')
        sw=()
        # The GPU encoder crashes on frames under ~120px; x264 handles them but needs even sizes.
        if ((w < 128 || h < 128)); then
          sw=(--no-hw)
          w=$((w / 2 * 2))
          h=$((h / 2 * 2))
        fi
        mkdir -p ~/Videos
        exec wl-screenrec --low-power=off "''${sw[@]}" -g "$x,$y ''${w}x$h" \
          -f ~/Videos/clip-"$(date +%F_%H-%M-%S)".mp4
      '';
    })
    # Discord refuses to start when outdated, so take it from unstable.
    # Local copy of nixpkgs#596428 (1.0.171 can't find its modules); drop once nixos-unstable has it.
    (unstable.discord.override {
      unwrappedDiscord = unstable.discord.unwrappedDiscord.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            ${lib.getExe pkgs.jq} --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    })
  ];

  # Nix can't apply Discord's self-updates, so stop it from asking for them.
  # Discord replaces this link with its own copy, so force relinks it on switch.
  xdg.configFile."discord/settings.json" = {
    text = builtins.toJSON {
      SKIP_HOST_UPDATE = true;
    };
    force = true;
  };

  xdg.mimeApps.defaultApplications = lib.genAttrs [
    "video/mp4"
    "video/webm"
    "video/x-matroska"
    "audio/flac"
    "audio/mpeg"
    "audio/ogg"
  ] (_: "mpv.desktop");
}
