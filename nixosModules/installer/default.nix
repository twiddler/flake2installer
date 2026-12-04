{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  scriptNames = lib.pipe (builtins.readDir ./scripts) [
    (lib.filterAttrs (_: type: type == "regular"))
    builtins.attrNames
    (lib.filter (lib.hasSuffix ".sh"))
    (lib.sort builtins.lessThan)
  ];
in
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
  ];

  options.flake2installer.dist = lib.mkOption {
    type = lib.types.path;
    description = "Flake directory containing the target NixOS configuration (flake.nix, flake.lock, and modules) to bundle into /iso/dist on the installation medium.";
  };

  config = {
    assertions = [
      {
        assertion = builtins.pathExists (config.flake2installer.dist + "/flake.nix");
        message = "flake2installer.dist must contain a flake.nix";
      }
    ];

    environment.systemPackages = [
      # Used by scripts/2-repart.sh and scripts/8-install-nixos.sh
      pkgs.jq
    ];

    users.motd = lib.mkDefault ''

      Installer scripts are in /iso/installer (run them in order):
      ${lib.concatMapStringsSep "\n" (name: "  ./${name}") scriptNames}
    '';

    environment.loginShellInit = ''
      case "$-" in
        *i*)
          if [ "$PWD" = "$HOME" ] && [ -d /iso/installer ]; then
            cd /iso/installer
          fi
          ;;
      esac
    '';

    isoImage.contents = [
      {
        source = ./scripts;
        target = "/installer";
      }
      {
        source = config.flake2installer.dist;
        target = "/dist";
      }
    ];
  };
}
