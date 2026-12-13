{ den, inputs, ... }:
{
  flake-file.inputs.apple-silicon = {
    url = "github:nix-community/nixos-apple-silicon";

    inputs = {
      flake-compat.follows = "";
      nixpkgs.follows = "nixpkgs";
    };
  };

  den.hosts.aarch64-linux.gemini.users.hidekazu = { };

  den.aspects.gemini = {
    includes = with den.aspects; [
      ai
      desktop
    ];

    nixos = { modulesPath, ... }: {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
        inputs.apple-silicon.nixosModules.apple-silicon-support
      ];

      boot.loader.systemd-boot.enable = true;

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-label/nixos";
          fsType = "ext4";
        };

        "/boot" = {
          device = "/dev/disk/by-label/EFI\\x20-\\x20NIXOS";
          fsType = "vfat";

          options = [
            "dmask=0022"
            "fmask=0022"
          ];
        };
      };

      hardware.asahi.enable = true;

      networking.networkmanager = {
        enable = true;
        wifi.backend = "iwd";
      };

      security.sudo-rs.wheelNeedsPassword = false;

      services.openssh.enable = true;
    };

    homeManager =
      { lib, config, ... }:
      {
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
