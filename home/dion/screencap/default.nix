# Works around arial's worn display cable: near-full-intensity colors turn pink.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Red, green and blue caps. Find new ones with `screencap-tune`.
  values = [
    "0.72"
    "0.72"
    "0.82"
  ];
  label = config.launchd.agents.screencap.config.Label;
in
{
  # Runs the source with Apple's swift (Command Line Tools), so nothing is built in Nix.
  launchd.agents.screencap = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/swift"
        "${./screencap.swift}"
      ]
      ++ values;
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  # Pauses the agent and adjusts the caps live, starting from `values` or the given ones.
  home.packages = [
    (pkgs.writeShellScriptBin "screencap-tune" ''
      launchctl bootout "gui/$(id -u)/${label}" 2>/dev/null
      # Ctrl-C reaches swift, which restores colors; the agent still restarts below.
      trap : INT
      /usr/bin/swift ${./screencap.swift} --tune ''${@:-${lib.concatStringsSep " " values}}
      launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/${label}.plist"
    '')
  ];
}
