{
  description = "Quartz builder for my-notes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    quartz = {
      url = "github:jackyzha0/quartz/v5";
      flake = false;
    };
  };

  outputs = { nixpkgs, quartz, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
    in {
      devShells = nixpkgs.lib.genAttrs systems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.nodejs_24 pkgs.git ];
            QUARTZ_SOURCE = quartz.outPath;
          };
        });
    };
}
