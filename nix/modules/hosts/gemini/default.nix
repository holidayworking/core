{ den, inputs, ... }:
let
  # llm-agents' shared-nixpkgs overlay needs a newer nixpkgs than Aurora pins, so
  # take its own builds instead.
  llmAgents = _final: prev: {
    llm-agents = inputs.llm-agents-nix.packages.${prev.stdenv.hostPlatform.system};
  };

  # oo7 0.6.0 in Aurora's nixpkgs can't unlock /org/freedesktop/secrets/aliases/default,
  # so 1Password fails to save secrets. Take every oo7 package from nixos-unstable (>= 0.7.1)
  # together: the PAM module and the daemon changed their socket protocol in 0.7.
  # Drop once Aurora's nixpkgs ships oo7 >= 0.7.1.
  oo7 = _final: prev: {
    inherit (inputs.nixos-unstable.legacyPackages.${prev.stdenv.hostPlatform.system})
      oo7
      oo7-pam
      oo7-portal
      oo7-server
      ;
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
      { lib, pkgs, ... }:
      {
        imports = [
          inputs.aurora.inputs.apple-silicon.nixosModules.default
          inputs.aurora.nixosModules.default
          inputs.aurora.nixosModules.image
          inputs.aurora.nixosModules.installed
        ];

        aurora = {
          desktop = "minimal";
          imageLayout = lib.mkForce null;
        };

        # Borealis lacks VK_EXT_descriptor_heap, which Rikka needs. Patch only the driver
        # in use: overriding pkgs.mesa would rebuild everything that depends on it. Drop
        # once Aurora's mesa has the extension.
        hardware.graphics.package = lib.mkForce (
          pkgs.mesa.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ../../../patches/mesa-descriptor-heap.patch ];

            # Linux 7.4 reports a private /dev/zero mapping as anonymous memory, which this
            # test does not expect. It fails without the patch too.
            postPatch = (old.postPatch or "") + ''
              substituteInPlace src/aurora/vulkan/tests/test-hk-host-alias.c \
                --replace-fail 'open("/dev/zero", O_RDONLY | O_CLOEXEC)' '-1'
            '';
          })
        );

        nixpkgs.overlays = [
          inputs.aurora.inputs.apple-silicon.overlays.default
          inputs.aurora.overlays.default
          oo7
        ];

        # Installed by Aurora at 26.05; overrides the 25.05 in den.default.
        system.stateVersion = lib.mkForce "26.05";
      };

    homeManager =
      { lib, config, ... }:
      {
        nixpkgs.overlays = lib.mkAfter [ llmAgents ];

        programs = {
          # Sized for the 1.6 scale below.
          ghostty.settings.font-size = lib.mkForce "12";

          umbriel.settings.output.eDP-1 = {
            # 1600x1000 logical on the 2560x1600 panel: a multiple of the 1/120 step
            # that fractional-scale clients receive, and it divides both sides evenly.
            scale = 1.6;
            workspace_axis = "horizontal";
            workspaces = lib.catAttrs "name" config.programs.umbriel.settings.workspace;
          };
        };
      };
  };
}
