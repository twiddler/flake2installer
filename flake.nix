{
  description = "installifier — opinionated NixOS USB installer";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      nixosModules.default = ./nixosModules/installer;

      lib.mkInstallerIso =
        {
          system,
          dist,
          liveModules ? [ ],
        }:
        (nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            self.nixosModules.default
            { installifier.dist = dist; }
          ]
          ++ liveModules;
        }).config.system.build.isoImage;

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          burn = pkgs.callPackage ./packages/burn { };
          try-in-vm = pkgs.callPackage ./packages/try-in-vm { };
        }
      );
    };
}
