{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
with lib; let
  inherit (config) my;
  cfg = config.my.ssh;
  secrets-path = toString inputs.jaanonim-secrets;
  ssh-path = "${secrets-path}/ssh/${my.mainUser}";
  ssh-filenames-pub =
    builtins.filter (lib.hasSuffix ".pub")
    (builtins.attrNames (builtins.readDir ssh-path));
  ssh-filenames-key =
    builtins.filter (lib.hasSuffix ".key")
    (builtins.attrNames (builtins.readDir ssh-path));
  ssh-files-pub = map (name: "${ssh-path}/${name}") ssh-filenames-pub;
in {
  options.my.ssh = {
    enable = mkEnableOption "ssh server";
    insertPrivKeys = mkEnableOption "insertion of private keys to be used for auth";
  };

  config = {
    assertions = [
      {
        assertion = cfg.insertPrivKeys -> (my.sops && my.homeManager);
        message = "sops and home manager need to be enabled to insert private keys";
      }
    ];
    services.openssh = {
      inherit (cfg) enable;
      settings.PasswordAuthentication = !(my.sops && my.homeManager);
    };

    environment.systemPackages = [pkgs.ghostty.terminfo];

    users.users.${my.mainUser} = mkIf cfg.enable {
      openssh.authorizedKeys.keys = map builtins.readFile ssh-files-pub;
    };

    home-manager.users.${my.mainUser} = mkIf (my.sops && my.homeManager) {
      sops.secrets = recursiveMergeAttrs (
        map (name: {
          "ssh-key/${name}" = mkIf cfg.insertPrivKeys {
            sopsFile = "${ssh-path}/${name}";
            format = "binary";
            mode = "0400";
            path = "${my.homeDirectory}/.ssh/${lib.removeSuffix ".key" name}";
          };
        })
        ssh-filenames-key
      );
      home.file = recursiveMergeAttrs (map (name: {".ssh/${name}" = {source = "${ssh-path}/${name}";};}) ssh-filenames-pub);
    };
  };
}
