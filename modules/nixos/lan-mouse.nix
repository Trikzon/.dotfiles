# Firewall port for Lan Mouse, which runs as a Home Manager user service.
{ ... }: {
  networking.firewall.allowedUDPPorts = [ 4242 ];
}
