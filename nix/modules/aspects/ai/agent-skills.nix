{ inputs, ... }:
{
  flake-file.inputs = {
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    obsidian-skills = {
      url = "github:obsidianmd/obsidian-skills";
      flake = false;
    };

    vercel-labs-skills = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
  };

  den.aspects.ai.homeManager = {
    imports = [
      inputs.agent-skills.homeManagerModules.default
    ];

    programs.agent-skills = {
      enable = true;

      skills.enable = [
        "json-canvas"
        "obsidian-bases"
        "obsidian-cli"
        "obsidian-markdown"
        "react-best-practices"
      ];

      sources = {
        obsidian = {
          path = inputs.obsidian-skills.outPath;
          subdir = "plugins/obsidian/skills";
        };

        vercel-labs = {
          path = inputs.vercel-labs-skills.outPath;
          subdir = "skills";
        };
      };

      targets.claude.enable = true;
    };
  };
}
