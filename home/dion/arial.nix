# dion's home config on arial (macOS) only.
{ pkgs, ... }: {
  # Git signs every commit (git.nix). pinentry-mac asks for the key's
  # passphrase in a macOS dialog and can save it in the Keychain.
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry_mac;
  };
}
