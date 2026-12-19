{inputs, ...}: {
  system,
  osConfig,
  baseModules ? [
    ../modules
  ],
  hardwareModules ? [],
  profileModules ? [],
}:
inputs.nixpkgs.lib.nixosSystem rec {
  inherit system;
  pkgs = import inputs.nixpkgs {
    inherit system;
    overlays = [(import ../pkgs {lib = inputs.nixpkgs.lib;}).overlay] ++ builtins.attrValues (import ../overlays {inherit inputs;});
    config = {
      inherit (osConfig.my.nix) allowUnfree;
      cudaSupport = osConfig.my.nix.cuda;
    };
  };
  modules = (import ../modules/imports.nix {inherit system inputs;}) ++ baseModules ++ hardwareModules ++ profileModules;
  specialArgs = {
    inherit inputs;
    # pass re-extend lib with system info
    lib = inputs.nixpkgs.lib.extend (_: _: (import ./default.nix {inherit inputs system;}));
  };
}
