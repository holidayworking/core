{
  den.aspects.ai.homeManager =
    { lib, pkgs, ... }:
    let
      # shortcut: codegraph refuses Node.js 25+, drop once llm-agents.nix pins a supported version.
      codegraph = pkgs.llm-agents.codegraph.override {
        buildNpmPackage = pkgs.buildNpmPackage.override { nodejs = pkgs.nodejs_24; };
      };
    in
    {
      home.packages = [ codegraph ];

      mcp-servers.settings.servers.codegraph = {
        args = [
          "serve"
          "--mcp"
        ];

        command = lib.getExe codegraph;
      };

      programs.claude-code = {
        context = ''
          <!-- CODEGRAPH_START -->
          ## CodeGraph

          In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

          - **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
          - **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

          If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
          <!-- CODEGRAPH_END -->
        '';

        settings.permissions.allow = [
          "mcp__plugin_hm_codegraph__*"
        ];
      };
    };
}
