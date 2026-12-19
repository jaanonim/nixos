# Custom packages, auto-discovered from this directory: each <name>.nix file
# becomes pkgs.<name> via the exported overlay.
# Note: do not gate the overlay on pkgs.config here, NixOS derives pkgs.config
# from the nixpkgs.config option which depends on this pkgs set (infinite
# recursion). Unfree packages (rider-wrapped) refuse to evaluate when
# allowUnfree is false, just like their upstream counterparts. Filtering by
# unfreeFiles is left to consumers that need it (e.g. flake packages).
{lib}: let
  packageFiles = lib.filter (
    name: lib.hasSuffix ".nix" name && name != "default.nix"
  ) (builtins.attrNames (builtins.readDir ./.));
in {
  inherit packageFiles;

  # Files that depend on unfree packages
  unfreeFiles = ["rider-wrapped.nix" "rider-desktop.nix"];

  overlay = final: _prev:
    lib.listToAttrs (
      map (
        name:
          lib.nameValuePair
          (lib.removeSuffix ".nix" name)
          (final.callPackage "${./.}/${name}" {})
      )
      packageFiles
    );
}
