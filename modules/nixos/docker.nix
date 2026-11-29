# Docker for local project databases (Supabase CLI).
{ ... }: {
  virtualisation.docker = {
    enable = true;
    # Start dockerd on first use via its socket instead of at every boot.
    enableOnBoot = false;
    # Weekly cleanup of what dev projects build and run (Compose and Supabase
    # set this label); pulled images and named volumes are left alone.
    autoPrune = {
      enable = true;
      flags = [
        "--all"
        "--filter"
        "label=com.docker.compose.project"
        "--filter"
        "until=168h"
      ];
    };
  };
}
