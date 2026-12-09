{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
with lib; let
  inherit (config) my;
  gitPkg = pkgs.gitFull;
  email = "mat8mro@gmail.com";
  username = my.mainUser;
  signingKey = "${my.homeDirectory}/.ssh/id_ed25519";
in {
  config = mkIf (builtins.any (ele: (ele == (lib.removeSuffix ".nix" (baseNameOf __curPos.file)))) my.apps) {
    programs.git = {
      enable = true;
      package = gitPkg;
      lfs.enable = true;
    };

    home-manager.users.${my.mainUser} = mkIf my.homeManager {
      programs.git = {
        enable = true;
        package = gitPkg;
        settings = {
          user = {
            inherit email;
            name = username;
          };
          init.defaultBranch = "main";
          core.autocrlf = "input";
          github.user = username;
          credential.helper = "libsecret";
          push.autoSetupRemote = true;
        };
        signing = {
          signByDefault = true;
          format = "ssh";
          key = signingKey;
          allowedSigners = let
            ssh-path = "${toString inputs.jaanonim-secrets}/ssh/${my.mainUser}";
            ssh-filenames-pub = builtins.filter (lib.hasSuffix ".pub") (builtins.attrNames (builtins.readDir ssh-path));
            ssh-files-pub = map (name: "${ssh-path}/${name}") ssh-filenames-pub;
          in
            concatStringsSep "" (map (file: "${email} namespaces=\"git\" ${builtins.readFile file}") ssh-files-pub);
        };
        ignores = [
          ".envrc"
          ".direnv/"
        ];
      };
    };
  };
}
