# kitty terminal, following the system's light/dark theme.
{ ... }: {
  programs.kitty = {
    enable = true;
    autoThemeFiles = {
      light = "tokyo_night_day";
      dark = "tokyo_night_night";
      noPreference = "tokyo_night_night";
    };
  };
}
