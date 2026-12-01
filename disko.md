# Installing with disko

[disko](https://github.com/nix-community/disko) is an alternative to systemd-repart. It

- partitions drives,
- formats partitions,
- mounts filesystems

declaratively.

However, disko does not support dual-booting:

> Dual booting with other operating systems is not supported. -- https://github.com/nix-community/disko/blob/master/docs/quickstart.md?utm_source=chatgpt.com

Since I currently also have Windows on my machines, I have not tried disko yet.

## config

This might be a good config. I have not tried it yet. I only leave this here as a starting point in case I do want to try disko in the future.

```nix
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1"; # This is specific to the host. Replace this with a stable device identifier as described below.

    content = {
      type = "gpt";

      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
          };
        };

        root = {
          size = "100%";
          content = {
          type = "luks";
          name = "crypted";

          askPassword = true;

          settings = {
            allowDiscards = true; # "Allow using of discards (TRIM) […] may lead to the leak of information about the ciphertext device (filesystem type, used space etc.)", "disk lifetime would increase" -- https://askubuntu.com/a/243527
            bypassWorkqueues = true; # "Enabling this should improve performance on SSDs" -- https://mynixos.com/nixpkgs/option/boot.initrd.luks.devices.%3Cname%3E.bypassWorkqueues
          };

          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
```

Replace `/dev/nvme0n1` with a stable device identifier. You can determine a stable identifier with

```console
$ ls -d /dev/disk/by-id/*uuid* | grep -vE -- '-part[0-9]+$' | xargs -r -I{} sh -c 'echo "$1 -> $(readlink -f "$1")"' _ {}
```

```bash
# run disko, then …
$ nixos-generate-config
$ nixos-install
```
