#!/usr/bin/env bash

set -euo pipefail

flake_dir="/mnt/etc/nixos"

if [[ ! -f "$flake_dir/flake.nix" ]]; then
  echo "No flake.nix found in $flake_dir. Run 6-prepare-nixos-config.sh first." >&2
  exit 1
fi

config=""
if [[ $# -ge 1 && "$1" != -* ]]; then
  config="$1"
  shift
else
  configs=$(sudo nix eval \
    --extra-experimental-features 'nix-command flakes' \
    --no-write-lock-file \
    --json \
    "$flake_dir#nixosConfigurations" \
    --apply builtins.attrNames | jq -r '.[]')

  [[ -n "$configs" ]] || {
    echo "No nixosConfigurations found in $flake_dir/flake.nix." >&2
    exit 1
  }

  mapfile -t options <<< "$configs"

  if [[ ${#options[@]} -eq 1 ]]; then
    config="${options[0]}"
  else
    PS3="Select the NixOS configuration to install: "
    select choice in "${options[@]}"; do
      [[ -n "$choice" ]] || continue
      config="$choice"
      break
    done
  fi
fi

[[ -n "$config" ]] || exit 1

sudo nixos-install --flake "$flake_dir#$config" "$@"
