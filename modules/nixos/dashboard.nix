# The dashboard's host as a service, so other machines (arial) can connect over the LAN.
{ inputs, pkgs, ... }: {
  imports = [ inputs.dashboard.nixosModules.default ];

  # Binding the LAN needs an owner password (Settings > Account). Plain HTTP:
  # traffic is readable on the network, and passkeys don't work.
  services.dashboard = {
    enable = true;
    # Agents run as dion, with dion's git and claude logins.
    user = "dion";
    host = "0.0.0.0";
    openFirewall = true;
    publicUrl = "http://explorer:4040";
    extraPackages = [
      pkgs.unstable.claude-code
      pkgs.unstable.opencode
      pkgs.openssh
    ];
  };

  # Git over SSH uses the desktop session's agent (gcr-ssh-agent), since the key has a passphrase.
  systemd.services.dashboard-server.environment.SSH_AUTH_SOCK = "/run/user/1000/gcr/ssh";
}
