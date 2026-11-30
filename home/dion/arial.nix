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
  home.packages = [ pkgs.unstable.omniwm ];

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

  # ols needs odin, whose LLVM 18 doesn't build on macOS in nixpkgs 26.05. The
  # server stays configured, so an ols from a project's dev shell still starts.
  programs.nixvim.lsp.servers.ols.package = null;
}
