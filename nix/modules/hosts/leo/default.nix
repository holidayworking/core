{ inputs, ... }:
{
  flake-file.inputs.microvm = {
    url = "github:microvm-nix/microvm.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # A NixOS microVM run on the macOS hosts with vfkit (Virtualization.framework). Start it with
  # `make microvm/run`; the guest is built by the darwin linux-builder.
  den.hosts.aarch64-linux.leo.users.hidekazu = { };

  den.aspects.leo.nixos = { lib, ... }: {
    imports = [ inputs.microvm.nixosModules.microvm ];

    microvm = {
      hypervisor = "vfkit";

      interfaces = [
        {
          type = "user";
          id = "vfkit";
          mac = "02:00:00:00:00:01";
        }
      ];

      mem = 4 * 1024;

      # Mount the host's /nix/store instead of copying the closure into a disk image.
      shares = [
        {
          proto = "virtiofs";
          tag = "ro-store";
          source = "/nix/store";
          mountPoint = "/nix/.ro-store";
        }
      ];

      vcpu = 4;

      # vfkit runs on the macOS host, so take the runner's packages from aarch64-darwin.
      vmHostPackages = inputs.nixpkgs.legacyPackages.aarch64-darwin;
    };

    # base turns this on, but microvm.nix warns against it on a store shared over virtiofs.
    nix.optimise.automatic = lib.mkForce false;

    # hidekazu has no password in the guest.
    security.sudo-rs.wheelNeedsPassword = false;

    # The serial console is attached to the terminal running the VM.
    services = {
      getty.autologinUser = "hidekazu";

      openssh.enable = true;
    };
  };
}
