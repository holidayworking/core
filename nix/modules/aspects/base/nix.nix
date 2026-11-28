{ inputs, ... }:
{
  # Temporary: swiftc 6.4.2 fails to build on nixpkgs-unstable (malformed patch, fixed by
  # NixOS/nixpkgs@29a5e1be56). Drop once nixpkgs-unstable includes it.
  flake-file.inputs.nixos-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

  den.aspects.base = {
    os.nix = {
      optimise.automatic = true;

      settings = {
        experimental-features = [
          "flakes"
          "nix-command"
        ];

        extra-substituters = [ "https://cache.numtide.com" ];

        extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
      };
    };

    darwin = { pkgs, config, ... }: {
      nix = {
        linux-builder = {
          enable = true;
          package = pkgs.darwin.linux-builder-vz;

          config.virtualisation = {
            darwin-builder.diskSize = 40 * 1024;

            # vzvm is built with Swift; take it from nixos-unstable (see flake-file.inputs above).
            vz.package = inputs.nixos-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vzvm;
          };

          systems = [
            "aarch64-linux"
            "x86_64-linux"
          ];
        };

        settings.trusted-users = [ config.system.primaryUser ];
      };
    };
  };
}
