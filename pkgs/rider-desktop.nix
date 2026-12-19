{
  makeDesktopItem,
  rider-wrapped,
  ...
}:
makeDesktopItem {
  name = "jetbrains-rider";
  desktopName = "Rider";
  exec = "\"${rider-wrapped}/bin/rider\"";
  icon = "rider";
  type = "Application";
  # Don't show desktop icon in search or run launcher
  extraConfig.NoDisplay = "true";
}
