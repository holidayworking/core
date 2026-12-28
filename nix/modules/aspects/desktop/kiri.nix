{ inputs, ... }:
{
  flake-file.inputs.kiri = {
    # Released version, like the macOS app: main carries unreleased state migrations.
    url = "github:libracoder/kiri/v0.3.4";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.desktop =
    { user, ... }:
    {
      nixos = {
        imports = [ inputs.kiri.nixosModules.default ];

        # Kiri only opens these itself when INPUT's policy is drop, which NixOS's isn't:
        # DNS on the bridge gateways and the image mirror for builds.
        networking.firewall.interfaces."kiri+" = {
          allowedTCPPorts = [
            53
            47391
          ];

          allowedUDPPorts = [ 53 ];
        };

        services.kiri = {
          enable = true;

          users = [ user.userName ];
        };
      };

      homeManager =
        { lib, pkgs, ... }:
        {
          home = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
            packages = [ pkgs.local.kiri ];

            sessionPath = [ "$HOME/.kiri/bin" ];
          };
        };
    };
}
