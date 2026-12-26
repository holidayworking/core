{ inputs, ... }:
{
  flake-file.inputs.mcp-servers-nix = {
    url = "github:natsukium/mcp-servers-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.ai.homeManager = { lib, pkgs, ... }: {
    imports = [
      inputs.mcp-servers-nix.homeManagerModules.default
    ];

    mcp-servers = {
      programs = {
        context7.enable = true;

        nixos = {
          enable = true;

          # shortcut: one anthropic and one fastmcp test fail on macOS, drop once nixpkgs disables or fixes them.
          package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
            pkgs.mcp-nixos.override {
              python3Packages = pkgs.python3Packages.overrideScope (
                _final: prev: {
                  anthropic = prev.anthropic.overridePythonAttrs (old: {
                    disabledTests = old.disabledTests ++ [ "test_aiohttp_refused_connection_is_not_a_timeout" ];
                  });

                  fastmcp = prev.fastmcp.overridePythonAttrs (old: {
                    disabledTests = old.disabledTests ++ [ "test_storage_data_structure" ];
                  });
                }
              );
            }
          );
        };
      };

      settings.servers.cloudwatch = {
        args = [
          "--python"
          "3.13"
          "awslabs.cloudwatch-mcp-server@latest"
        ];

        command = lib.getExe' pkgs.uv "uvx";

        env = {
          AWS_PROFILE = "main";
          AWS_REGION = "ap-northeast-1";
          FASTMCP_LOG_LEVEL = "ERROR";
          # Override PYTHONPATH inherited from devShells (e.g. aws-sam-cli),
          # which otherwise shadows uvx's packages with incompatible ones.
          PYTHONPATH = "";
        };
      };
    };

    programs.mcp.enable = true;
  };
}
