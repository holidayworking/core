{
  den.aspects.ai.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.llm-agents.crit ];
  };
}
