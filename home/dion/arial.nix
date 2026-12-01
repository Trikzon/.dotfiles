# dion's home config on arial (macOS) only.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Puts gpg on PATH; explorer gets it from the system instead (base.nix).
  programs.gpg.enable = true;

  # Git signs every commit (git.nix). pinentry-mac asks for the key's
  # passphrase in a macOS dialog and can save it in the Keychain.
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry_mac;
  };

  # Loads the SSH key's passphrase from the Keychain, so pushes work after a
  # reboot. UseKeychain is Apple-only; explorer's OpenSSH would reject it.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
      UseKeychain = "yes";
    };
  };

  # OmniWM: niri-style scrolling tiling on macOS, with niri's binds on ⌥ as Mod (only in unstable).
  # ⌥T and ⌥E (new kitty/Finder window) are skhd's, in the host config.
  home.packages = [
    pkgs.unstable.omniwm
    pkgs.dashboard
  ];

  # Runs the copy in Home Manager Apps, the one granted Accessibility. Restarts
  # it after a crash, but not after quitting it from its menu.
  launchd.agents.omniwm = {
    enable = true;
    config = {
      Program = "${config.home.homeDirectory}/Applications/Home Manager Apps/OmniWM.app/Contents/MacOS/OmniWM";
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
    };
  };

  # Keeps Lan Mouse running without a terminal; the GUI reuses this daemon. Its
  # binary needs its own Device Control and Input Monitoring grants, not kitty's.
  launchd.agents.lan-mouse = {
    enable = true;
    config = {
      ProgramArguments = [
        (lib.getExe pkgs.unstable.lan-mouse)
        "daemon"
      ];
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/lan-mouse.log";
    };
  };

  # The schema is strict (every key required), so this is OmniWM's own full file
  # with niri's gaps, border and sizing edited in. A writable copy, not a link:
  # OmniWM rewrites it even when nothing changed, and errors on a read-only file.
  # Each switch overwrites GUI changes, so edit this file instead.
  home.activation.omniwmSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p "${config.xdg.configHome}/omniwm"
    run rm -f "${config.xdg.configHome}/omniwm/settings.toml"
    run cp ${./omniwm/settings.toml} "${config.xdg.configHome}/omniwm/settings.toml"
    run chmod 644 "${config.xdg.configHome}/omniwm/settings.toml"
  '';

  # Syncs the Obsidian vault with explorer. macOS guards ~/Documents, so Syncthing
  # may need access granted in System Settings > Privacy & Security.
  services.syncthing = {
    enable = true;
    settings = {
      devices.explorer.id = "4GRUAE2-DWMHSHV-UC6KFBH-CI3OFYV-2SRL6JC-2Y4M5DY-ZGKI2H6-NI2F3QY";
      folders."${config.home.homeDirectory}/Documents/Notes" = {
        id = "notes";
        devices = [ "explorer" ];
        versioning.type = "staggered";
      };
    };
  };

  # `brew` on PATH (Homebrew is set up in hosts/arial); what its installer
  # would otherwise append to ~/.zprofile by hand.
  programs.zsh.profileExtra = ''eval "$(/opt/homebrew/bin/brew shellenv)"'';

  # ⌥Space opens Spotlight instead of ⌘Space. -dict-add changes only this shortcut;
  # system.defaults would replace every shortcut set in System Settings.
  home.activation.spotlightShortcut = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
      '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>524288</integer></array><key>type</key><string>standard</string></dict></dict>'
    run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';

  # ols needs odin, whose LLVM 18 doesn't build on macOS in nixpkgs 26.05;
  # unstable's does.
  programs.nixvim.lsp.servers.ols.package = pkgs.unstable.ols;
}
