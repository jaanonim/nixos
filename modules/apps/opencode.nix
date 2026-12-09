{
  pkgs,
  config,
  lib,
  jaanonim-pkgs,
  ...
}:
with lib; let
  inherit (config) my;
  llama-swap-ip = "localhost"; # Hardcoded for now, could be made configurable if needed
in {
  config = mkIf (builtins.any (ele: (ele == (lib.removeSuffix ".nix" (baseNameOf __curPos.file)))) my.apps) {
    my._packages = [
      jaanonim-pkgs.opencode
    ];

    home-manager.users.${my.mainUser} = mkIf my.homeManager {
      programs.opencode = {
        enable = true;
        package = jaanonim-pkgs.opencode;
        enableMcpIntegration = true;

        agents = {
          save-plan = lib.root /config/opencode/agents/save-plan.md;
        };

        skills = {
          save-plan = lib.root /config/opencode/skills/save-plan.md;
        };

        cli = {
          keybinds = {
            "agent.cycle" = "tab";
          };
          session = {
            verbosity = "high";
          };
        };

        settings = {
          update = "disable";
          experimental = {
            todo = true;
            subagent_depth = 2;
          };

          plugins = ["opencode-wakatime"]; # Broken: "@alergeek-ventures/opencode"

          permissions = builtins.fromJSON (builtins.readFile (lib.root /config/opencode/permissions.json));

          # disabled_providers = ["openai"];
          providers = mkIf my.containers.llama.enable {
            llama-swap = {
              npm = "@ai-sdk/openai-compatible";
              name = "llama-swap";
              options = {
                baseURL = "http://${llama-swap-ip}:${toString my.containers.llama.port}/v1";
              };
              models =
                mapAttrs (modelName: modelCfg: {
                  name = modelName;
                  limit = {
                    inherit (modelCfg) context output;
                  };
                })
                my.containers.llama.models;
            };
          };
        };

        context = builtins.readFile (lib.root /config/opencode/agent.md);
      };

      programs.mcp = let
        nodeBin = "${pkgs.nodejs_22}/bin";
        markitdown-mcp = pkgs.markitdown-mcp.overridePythonAttrs (old: {
          dependencies =
            (old.dependencies or [])
            ++ (with pkgs.python3Packages; [
              mammoth
              lxml
              openpyxl
              pandas
              xlrd
              python-pptx
              pdfminer-six
              pdfplumber
            ]);
        });
      in {
        enable = true;
        servers = {
          pdf-reader = {
            type = "stdio";
            command = "${nodeBin}/npx";
            args = ["-y" "@sylphx/pdf-reader-mcp"];
            enabled = false;
            env = {
              PATH = "${nodeBin}:/usr/bin:/bin";
            };
          };
          nixpkgs-search = {
            type = "stdio";
            command = "${pkgs.uv}/bin/uvx";
            args = ["mcp-nixos"];
            enabled = true;
          };
          context7 = {
            type = "stdio";
            command = "${nodeBin}/npx";
            args = ["-y" "@upstash/context7-mcp@latest"];
            enabled = true;
            env = {
              PATH = "${nodeBin}:/usr/bin:/bin";
            };
          };
          markitdown = {
            command = lib.getExe markitdown-mcp;
            enabled = false;
          };
          playwright = {
            enabled = false;
            command = lib.getExe pkgs.playwright-mcp;
            args = ["--headless"];
          };
        };
      };
    };
  };
}
