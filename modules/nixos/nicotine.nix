# Firewall ports for Nicotine+ (Soulseek), which runs as a Home Manager package.
{ ... }: {
  # Peers connect in to download your shares. Nicotine+ listens on the first
  # free port in this range (its default).
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 2234;
      to = 2239;
    }
  ];
}
