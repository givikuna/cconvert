{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        cconvert = pkgs.ocamlPackages.buildDunePackage {
          pname = "cconvert";
          version = "0.1.0";
          minimalOCamlVersion = "4.14";
          src = ./.;
          meta.mainProgram = "cconvert";
        };
        default = cconvert;
      });
    };
}
