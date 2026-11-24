#!/usr/bin/env bash

set -euo pipefail

sudo mkdir -p /mnt/etc/nixos
sudo cp -rT --no-preserve=mode,ownership /iso/dist /mnt/etc/nixos
sudo nixos-generate-config --root /mnt --show-hardware-config | sudo tee /mnt/etc/nixos/hardware-configuration.nix >/dev/null
