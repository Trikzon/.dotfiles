# Firewall ports for Syncthing, which runs as a Home Manager user service.
{ ... }: {
  # Home Manager can't open ports, and services.syncthing.openDefaultPorts
  # would start a second, system-wide instance. Only Tailscale may connect.
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 22000 ];
    # QUIC.
    allowedUDPPorts = [ 22000 ];
  };
}
