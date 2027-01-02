# core

My development environment.

## Hosts

| Host   | Platform               | OS    |
| ------ | ---------------------- | ----- |
| aries  | Mac mini (M6)          | macOS |
| taurus | MacBook Air (M2, 2022) | macOS |
| gemini | MacBook Air (M2, 2022) | NixOS |
| cancer | Amazon EC2             | NixOS |

## Setup

### macOS Setup

#### Step 1: Clone the repository

```shell
mkdir -p ~/src/github.com/holidayworking
cd ~/src/github.com/holidayworking
git clone git@github.com:holidayworking/core.git
cd core
```

#### Step 2: Place the SOPS age key

```shell
mkdir -p ~/.config/sops/age
echo "<AGE_PRIVATE_KEY>" > ~/.config/sops/age/keys.txt
chmod 600 ~/.config/sops/age/keys.txt
```

#### Step 3: Run the setup

Pass the host name from the [Hosts](#hosts) table via `HOST`; it is not
configured yet, so it cannot be detected.

```shell
make darwin/setup HOST=aries
```

### NixOS Setup

#### MacBook Air

##### Step 1: Install Aurora NixOS

On the MacBook Air itself, booted into macOS, download `Aurora-Installer-*.dmg`
from the
[aurora-installer releases](https://github.com/aurora-silicon/aurora-installer/releases)
page and run the app. Choose Aurora NixOS with the minimal profile; the `gemini`
configuration provides the desktop. Follow the app's instructions to finish the
setup in Recovery.

##### Step 2: Create the user

On first boot, create the `hidekazu` user and set the host name to `gemini` in
the setup wizard. Wi-Fi uses the networks saved in macOS.

Check the Wi-Fi connection. `wld0` should be `connected`:

```shell
nmcli device
ping -c 3 github.com
```

If it is `disconnected`, connect by hand, entering the Wi-Fi password at the
prompt. If a WPA3-only network fails with `The Wi-Fi network could not be found`,
use a WPA2 one.

```shell
nmcli device wifi list
sudo nmcli --ask device wifi connect "<SSID>"
```

To disconnect, run the following. Wi-Fi stays off until you reconnect with
`sudo nmcli device connect wld0` or reboot.

```shell
sudo nmcli device disconnect wld0
```

##### Step 3: Copy the SOPS age key

`sops-nix` needs it to switch to the `gemini` configuration. Copy it from the
macOS installation on the same MacBook Air, where it must already be in
`~/.config/sops/age/keys.txt` (see [macOS Setup](#macos-setup)).

Find the partition and the UUID of the `Macintosh HD - Data` volume.

```shell
sudo apfuse scan /dev/nvme0n1
```

Mount the volume read-only, entering the macOS login password at the prompt. If
it fails with `Resource temporarily unavailable`, the Secure Enclave is still
starting; wait a moment and retry.

```shell
sudo mkdir -p /mnt/macos
systemd-ask-password -n "macOS password:" |
  sudo mount -t apfs -o ro,volume_uuid=<UUID>,passphrase_fd=0 \
    /dev/nvme0n1p<N> /mnt/macos
```

Copy the key and unmount the volume.

```shell
mkdir -p ~/.config/sops/age
sudo install -m 600 -o "$(id -u)" -g "$(id -g)" \
  /mnt/macos/Users/hidekazu/.config/sops/age/keys.txt \
  ~/.config/sops/age/keys.txt
sudo umount /mnt/macos
```

##### Step 4: Switch to the `gemini` configuration

First relabel the EFI system partition. The installer labels it `EFI - AUROR`,
but the `gemini` configuration mounts `/boot/efi` by the `AURORA_EFI` label.
Check that `AURORA_EFI` appears alongside `AURORA_BOOT` and `AURORA_ROOT`:

```shell
sudo fatlabel "$(findmnt -no SOURCE /boot/efi)" AURORA_EFI
ls -l /dev/disk/by-label/
```

`fatlabel` may warn that the boot sector differs from its backup at offset 65;
that is the dirty flag of the mounted volume and is harmless.

Then switch:

```shell
mkdir -p ~/src/github.com/holidayworking
cd ~/src/github.com/holidayworking
git clone https://github.com/holidayworking/core.git
cd core
sudo nixos-rebuild switch --flake .#gemini
sudo reboot
```

##### Step 5: Enroll a fingerprint for Touch ID

Fingerprints enrolled in macOS are not shared. Run this in the desktop session
and enter the password at the prompt. Rest the finger on the power button
without pressing it, since a press suspends the Mac.

```shell
fprintd-enroll
```

The first `sudo` after each boot asks for the password; Touch ID works after
that.

#### Amazon EC2

Run these steps from a macOS host set up as above. The AMI is built with the
nix-darwin `linux-builder`, and all AWS commands use the `main` profile.

##### Step 1: Build and upload the AMI

Build the AMI, upload it to EC2, and store its ID in the SSM parameter
`/core/computing/cancer/ami-id`.

```shell
aws sso login --profile main
make nixos/build-ami
```

##### Step 2: Store the Tailscale auth key

The instance reads this key at boot to join the Tailscale network.

Generate a non-reusable, non-ephemeral key on the
[Keys](https://login.tailscale.com/admin/settings/keys) page of the Tailscale
admin console. Keys expire within 90 days, so generate a new one whenever the
instance is recreated.

```shell
aws ssm put-parameter \
  --name /core/computing/cancer/tailscale-auth-key \
  --value "<TAILSCALE_AUTH_KEY>" \
  --type SecureString \
  --overwrite \
  --profile main
```

##### Step 3: Deploy the stack

Deploy `CoreStack`, which launches the instance from the AMI.

```shell
vp exec --filter @infrastructures/aws cdk deploy CoreStack --profile main
```

##### Step 4: Place the SOPS age key

Once the instance has joined the Tailscale network, copy the age key from this
host. `cancer` is resolved by Tailscale MagicDNS. The `sops-nix` service fails
at first boot because the key is missing, so restart it to decrypt the secrets.

```shell
ssh cancer "mkdir -p ~/.config/sops/age"
scp ~/.config/sops/age/keys.txt cancer:~/.config/sops/age/keys.txt
ssh cancer "chmod 600 ~/.config/sops/age/keys.txt"
ssh cancer "systemctl --user restart sops-nix"
```

##### Step 5: Apply the configuration

Build and switch to the latest configuration on `cancer` over SSH. The build
runs on `cancer` itself.

```shell
make nix/switch TARGET_HOST=cancer
```
