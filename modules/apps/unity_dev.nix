{
  pkgs,
  config,
  lib,
  ...
}:
with lib;
let
  inherit (config) my;
in {
  config = mkIf (builtins.any (ele: (ele == (lib.removeSuffix ".nix" (baseNameOf __curPos.file)))) my.apps) {
    my._packages = with pkgs; [
      rider-wrapped
      unityhub
    ];

    home-manager.users.${my.mainUser}.home.file = mkIf my.homeManager {
      ".local/share/applications/jetbrains-rider.desktop".source = "${pkgs.rider-desktop}/share/applications/jetbrains-rider.desktop";
    };
  };
}
