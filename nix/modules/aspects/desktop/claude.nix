{ inputs, ... }:
{
  den.aspects.desktop = {
    # Claude Desktop only honors disableAutoUpdates from managed preferences.
    darwin.managedPreferences."com.anthropic.claudefordesktop".disableAutoUpdates = true;

    homeManager =
      {
        lib,
        pkgs,
        config,
        ...
      }:
      let
        configPath =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "${config.home.homeDirectory}/Library/Application Support/Claude/claude_desktop_config.json"
          else
            "${config.xdg.configHome}/Claude/claude_desktop_config.json";

        staticConfig = inputs.mcp-servers-nix.lib.mkConfig pkgs {
          inherit (config.mcp-servers) programs settings;
        };
      in
      {
        imports = [ inputs.mcp-servers-nix.homeManagerModules.default ];

        home = {
          # Claude Desktop rewrites claude_desktop_config.json on launch, so a
          # plain home.file symlink cannot survive. Merge the Nix-managed settings
          # into the existing file on activation instead, letting Nix own the
          # mcpServers key while preserving anything else Claude Desktop wrote.
          activation.claudeDesktopConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] (
            lib.hm.generators.mkImpureConfigMerger {
              inherit pkgs;
              empty = "{}";
              format = "json";
              jqOperation = "$dynamic + $static";
              path = configPath;
              staticSettings = staticConfig;
            }
          );

          packages = [ pkgs.llm-agents.claude-desktop ];
        };

        mcp-servers.settings.servers = { };

        xdg.autostart = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          enable = true;

          entries = [
            "${pkgs.llm-agents.claude-desktop}/share/applications/com.anthropic.Claude.desktop"
          ];
        };
      };
  };
}
