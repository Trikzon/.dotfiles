# RomM, a self-hosted ROM manager. nginx serves it on localhost only; Tailscale
# Serve (set up by hand: `tailscale serve --bg 8385`) adds HTTPS and the tailnet access.
{ config, lib, ... }:
let
  port = 8385;
  url = "https://explorer.taila07179.ts.net";
in
{
  services.romm = {
    enable = true;
    nginx.virtualHost = "explorer";
    dataDir = "/mnt/storage/Applications/RomM";
    # Created by hand (metadata provider keys): a quoted string, so it stays out of the store.
    environmentFile = "/mnt/storage/Applications/RomM/romm.env";
    extraEnvironment = {
      # Invite and password-reset links; the module can't know TLS ends at Tailscale.
      ROMM_BASE_URL = url;
      ROMM_SESSION_SECURE_COOKIE = "true";
    };
  };

  # The drive is mounted with nofail; without this RomM would start on an empty
  # library in the root filesystem when it's missing.
  systemd.services.romm.unitConfig.RequiresMountsFor = [ "/mnt/storage" ];

  # Only RomM uses this PostgreSQL instance, so: no TCP, and only the romm role
  # may use the romm database (plus postgres, for the module's setup script).
  # Another app on this instance needs its own line here.
  services.postgresql = {
    # The module only creates the default directory, so this one is made by hand.
    dataDir = "/mnt/storage/Applications/PostgreSQL/${config.services.postgresql.package.psqlSchema}";
    settings.listen_addresses = lib.mkForce "";
    authentication = lib.mkForce ''
      local all postgres peer map=postgres
      local romm romm peer
    '';
  };

  services.nginx.virtualHosts.explorer.listen = [
    {
      addr = "127.0.0.1";
      inherit port;
    }
  ];
}
