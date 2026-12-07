{
  description = "C++26 for computational scientists: 10-minute talk";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      typst = pkgs.typst.withPackages (p: [
        p.touying_0_8_0
        p.codly_1_3_0
        p.codly-languages_0_1_10
      ]);

      common = [
        typst
        pkgs.gcc16
        pkgs.gnumake
        pkgs.imagemagick
        pkgs.watchexec
      ];
    in {
      devShells.${system} = {
        default = pkgs.mkShell { packages = common; };
        mpi = pkgs.mkShell { packages = common ++ [ pkgs.openmpi ]; };
      };
    };
}
