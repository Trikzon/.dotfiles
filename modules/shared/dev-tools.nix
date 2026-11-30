# Language toolchains available everywhere, outside project dev shells.
{ lib, pkgs, ... }: {
  environment.systemPackages =
    with pkgs;
    [
      nodejs
      gnumake
      go
      rustc
      cargo
      rustfmt
      clippy
    ]
    # On macOS, Apple's clang from the Xcode Command Line Tools is the C
    # compiler; a Nix gcc earlier on PATH would take over `cc`.
    ++ lib.optional stdenv.hostPlatform.isLinux gcc;
}
