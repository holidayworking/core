{
  den.aspects.base = {
    os = {
      programs.nh = {
        enable = true;

        clean = {
          enable = true;
          extraArgs = "--keep 5 --no-direnv";
        };
      };

      services.tailscale.enable = true;
    };

    nixos = { lib, pkgs, ... }: {
      boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

      programs.nix-ld.enable = true;

      security.sudo-rs.enable = true;

      time.timeZone = "Asia/Tokyo";
    };

    darwin = { config, ... }: {
      networking = {
        computerName = config.networking.hostName;

        knownNetworkServices = [
          "Ethernet"
          "Wi-Fi"
        ];

        # Tailscale 1.106+ no longer answers single-label names, and macOS ignores tailscaled's own search domain
        search = [ "tail13adf.ts.net" ];
      };

      services.tailscale.overrideLocalDns = true;

      system.defaults.SoftwareUpdate.AutomaticallyInstallMacOSUpdates = true;
    };

    homeManager = { lib, pkgs, ... }: {
      home.packages = with pkgs; [
        corepack_24
        gnumake
        nodejs_24
      ];

      programs = {
        direnv.enable = true;
        jq.enable = true;
      };

      targets.darwin = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        copyApps.enable = true;
        linkApps.enable = false;
      };
    };
  };
}
