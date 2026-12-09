{callPackage}: let
  rev = "b969b2d4d3d1f7fae600d9ef3920fbe1c9ee105a";
  src = fetchGit {
    url = "ssh://git@github.com/Alergeek-Ventures/opencode.git";
    inherit rev;
    shallow = true;
  };
  node_modules = callPackage "${src}/nix/node_modules.nix" {
    rev = builtins.substring 0 7 rev;
  };
in
  (callPackage "${src}/nix/opencode.nix" {inherit node_modules;}).overrideAttrs {
    # The local package loader uses name as the attribute key.
    name = "opencode";
  }
