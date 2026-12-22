# Tailscale VPN, so other devices (the Thor) can reach explorer's services over HTTPS.
{ ... }: {
  services.tailscale = {
    enable = true;
    # UDP 41641, so peers connect directly instead of through Tailscale's relays.
    openFirewall = true;
  };
}
