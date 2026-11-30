# TODO

- [ ] Install NixOS on arial, following https://github.com/nix-community/nixos-apple-silicon/blob/main/docs/uefi-standalone.md
  - In macOS: `curl https://alx.sh | sh`, shrink macOS by at least 20 GB, install "UEFI environment only" named NixOS
  - `dd` the latest release ISO to a USB drive, boot it, partition exactly as the guide says (only the free space)
  - First install the guide's minimal `/etc/nixos` config, plus NetworkManager and git; it reuses the installer's kernel
  - After booting: clone `~/.dotfiles`, copy `/etc/nixos/hardware-configuration.nix` to `hosts/arial/`, `git add` it
  - `sudo nixos-rebuild switch --flake ~/.dotfiles#arial`; this compiles the Asahi kernel (no binary cache), so expect a long first build
  - Then check: Wi-Fi, sound, suspend on lid close, Noctalia's battery and brightness, the keyboard layout (guide mentions `hid_apple iso_layout=0`)

- [ ] Add Windows to the systemd-boot menu (its ESP is on the Windows disk, UUID `8451-BA5A`)
  - Afterwards, optionally hide the menu: `boot.loader.timeout = 0;`
- [ ] Encrypt the storage drive with LUKS
  - Back up, reformat, restore, then redo the storage group ACLs (see `hosts/explorer/default.nix`)
  - Unlock at boot with a keyfile on the encrypted root
- [ ] Upgrade to NixOS 26.11 once released (26.05 support ends around the end of December)
  - Read the release notes' incompatibilities, bump `nixos-26.05` and `release-26.05` in `flake.nix`
  - If 26.11 has FreeChaF and PokeMini, take RetroArch from stable instead of unstable (`home/dion/retroarch.nix`)
- [ ] Import the signing key into work's GPG keyring; until then, commits made as work fail to sign
  - As dion (work can't read /home/dion): `gpg --export-secret-keys F2EDF21F8BED59D5 | sudo -u work gpg --import`
- [ ] Watch for another MT7922 firmware hang now that ASPM is off (`hosts/explorer/default.nix`)
  - Power saving off alone didn't fix it; the hang recurred on 2026-11-16 at 20:46
  - If it recurs: try `sudo modprobe -r mt7921e && sudo modprobe mt7921e` before rebooting, then read NetworkManager's INFO logs
  - If ASPM fixes it, test turning `wifi.powersave` back on (`modules/nixos/network.nix`)
  - Once settled, remove `networking.networkmanager.logLevel = "INFO"`
- [ ] Tear down a worktree's Docker stack before removing it: `supabase stop --no-backup`, `docker compose down -v`
  - The weekly `docker-prune` leaves named and anonymous volumes alone, so deleted worktrees leave theirs behind
  - Orphaned now: brave-heron, cosy-walrus, daring-yak, gentle-yak, quiet-yak, rapid-zebra, witty-panda
