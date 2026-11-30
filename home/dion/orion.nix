# Orion (Kagi's WebKit browser), dion's default browser on arial.
# Installed as a Homebrew cask (hosts/arial). Extensions (uBlock Origin, Bitwarden) live in its profile.
{ lib, pkgs, ... }: {
  # Merged into Orion's preferences key by key; the rest (login token, window
  # state, toolbar layout) stays Orion's own. Takes effect after relaunching Orion.
  targets.darwin.defaults."com.kagi.kagimacOS" = {
    # "Standard" tab layout in Settings → Tabs: the address bar gets the full
    # toolbar width, which matters in a half-screen column.
    TabStyle = "horizontal";
    # Lets it install Firefox and Chrome extensions.
    WebExtInstallPermission = "allowAll";
    HyperlinkAuditingEnabled = false;
    NetworkPredictionEnabled = false;
    WebAutomaticDashSubstitutionEnabled = false;
    WebAutomaticQuoteSubstitutionEnabled = false;
    WebAutomaticSpellingCorrectionEnabled = false;
  };

  # No-op when Orion is already the default; otherwise macOS asks to confirm.
  home.activation.defaultBrowser = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.defaultbrowser}/bin/defaultbrowser kagimacos
  '';
}
