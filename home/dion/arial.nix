# dion's home config on arial (macOS) only.
{ pkgs, ... }: {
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

  # ols needs odin, whose LLVM 18 doesn't build on macOS in nixpkgs 26.05. The
  # server stays configured, so an ols from a project's dev shell still starts.
  programs.nixvim.lsp.servers.ols.package = null;
}
