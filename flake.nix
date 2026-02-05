{
  description = "Wheel Wizard - Mario Kart Wii Mod Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachSystem ["x86_64-linux" "aarch64-linux"] (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        packages = {
          wheel-wizard = pkgs.callPackage ./default.nix {};
          default = self.packages.${system}.wheel-wizard;
        };
      }
    )
    // {
      overlays.default = final: prev: {
        wheel-wizard = final.callPackage ./default.nix {};
      };
    };
}
