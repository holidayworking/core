{ den, inputs, ... }:
let
  # llm-agents' shared-nixpkgs overlay needs a newer nixpkgs than Aurora pins, so
  # take its own builds instead.
  llmAgents = _final: prev: {
    llm-agents = inputs.llm-agents-nix.packages.${prev.stdenv.hostPlatform.system};
  };
in
{
  flake-file.inputs.aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";

  den.hosts.aarch64-linux.gemini = {
    # Aurora's pinned nixpkgs, so its binary cache serves the kernel, mesa and the rest.
    instantiate = inputs.aurora.inputs.nixpkgs.lib.nixosSystem;

    users.hidekazu = { };
  };

  den.aspects.gemini = {
    includes = with den.aspects; [
      ai
      desktop
    ];

    nixos =
      { lib, ... }:
      {
        imports = [
          inputs.aurora.inputs.apple-silicon.nixosModules.default
          inputs.aurora.nixosModules.default
          inputs.aurora.nixosModules.image
          inputs.aurora.nixosModules.installed
        ];

        aurora = {
          desktop = "gnome";
          imageLayout = lib.mkForce null;
        };

        nixpkgs.overlays = [
          inputs.aurora.inputs.apple-silicon.overlays.default
          inputs.aurora.overlays.default
        ];

        # Installed by Aurora at 26.05; overrides the 25.05 in den.default.
        system.stateVersion = lib.mkForce "26.05";
      };

    homeManager =
      { lib, ... }:
      {
        nixpkgs.overlays = lib.mkAfter [ llmAgents ];

        programs.ghostty.settings.font-size = lib.mkForce "12";
      };
  };
}
