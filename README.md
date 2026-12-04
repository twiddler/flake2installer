![flake2installer](logo.webp)

An opinionated NixOS USB installer that installs NixOS and your custom NixOS configuration in one go.

# Motivation

I want a NixOS installation medium that installs

1. NixOS and
2. my custom configuration

at the same time.

The default GUI installer (Calamares) does not support installing a custom NixOS configuration, so I have to use other tools.

This is a guide and a collection of helper scripts to do that.

# Usage

Add this repository as a flake input in your configuration repository and pass a `dist/` directory containing the NixOS flake you want installed into `/etc/nixos/` (`flake.nix`, `flake.lock`, and any imported modules, exporting `nixosConfigurations.<name>`):

```nix
{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    flake2installer = {
      url = "github:twiddler/flake2installer";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, flake2installer, ... }:
    let
      system = "x86_64-linux";
    in
    {
      packages.${system}.iso = flake2installer.lib.mkInstallerIso {
        inherit system;
        dist = ./dist;
        # Optional: customize the live ISO environment itself
        # liveModules = [ { console.keyMap = "de"; } ];
      };

      # Optional: expose `burn` and `try-in-vm` in a dev shell
      devShells.${system}.default = nixpkgs.legacyPackages.${system}.mkShell {
        packages = [
          flake2installer.packages.${system}.burn
          flake2installer.packages.${system}.try-in-vm
        ];
      };
    };
}
```

# Building, testing, and flashing

1. Build the custom `.iso`:

   ```console
   $ nix build .#iso
   ```

2. Test it in a virtual machine:

   ```console
   // If you configured your devShell:
   $ try-in-vm

   // Otherwise:
   $ nix run github:twiddler/flake2installer#try-in-vm
   ```

3. Flash it onto a USB drive (erases the selected USB drive):

   ```console
   // If you configured your devShell:
   $ burn

   // Otherwise:
   $ nix run github:twiddler/flake2installer#burn
   ```

# Prerequisites

This installer requires:

- a UEFI machine with
- a single disk that uses
- GPT partitioning.

# Installing

1. If you want to dual-boot Windows on the same disk, (install Windows first, then) shrink the Windows volume in Windows Disk Management and leave the freed space unallocated.

2. Boot from the USB drive (or VM). The initial shell starts in `/iso/installer`.

3. If you need a German keyboard layout:

   ```console
   $ ./0-configure-keyboard.sh
   ```

4. Create the LUKS key file:

   ```console
   $ ./1-create-luks-key.sh
   ```

5. If you want to dual-boot Windows, reuse the existing ESP partition without formatting or resizing it. Copy `/iso/installer/repart.d` to a writable directory without `0-esp.conf` and point `systemd-repart` to that directory (because `/iso/installer/` is read-only).

6. Create and format partitions:

   ```console
   $ ./2-repart.sh
   ```

7. Open the new LUKS root partition. Replace `/dev/nvme0n1` with the disk you just partitioned:

   ```console
   $ ./3-open-luks.sh /dev/nvme0n1
   ```

   The unlocked device is `/dev/mapper/nixos-root`.

8. Mount the unlocked root and the EFI System Partition (ESP):

   ```console
   $ ./4-mount-fs-for-installing.sh
   ```

9. Verify that both `/mnt` and `/mnt/boot` are listed:

   ```console
   $ ./5-verify-mounts.sh
   ```

10. Copy your bundled `/iso/dist` configuration to `/mnt/etc/nixos` and generate `hardware-configuration.nix`:

    ```console
    $ ./6-prepare-nixos-config.sh
    ```

11. The installer needs internet to download packages. If you're not already online (for example, over Ethernet), connect to Wi-Fi:

    ```console
    $ ./7-connect-to-wifi.sh
    ```

12. Install NixOS:

    ```console
    $ ./8-install-nixos.sh
    ```

13. Reboot:

    ```console
    $ sudo reboot now
    ```
