{
  description = "Quill code editor";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          quill = pkgs.callPackage ./nix/package.nix { };
          default = self.packages.${system}.quill;
        });

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.quill}/bin/quill";
        };
      });

      nixosModules.default = import ./nix/module.nix { inherit self; };
      nixosModules.quill = self.nixosModules.default;
    };
}
