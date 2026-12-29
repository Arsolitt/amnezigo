{
  description = "Amnezigo — AmneziaWG configuration generator CLI and Go library";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
      commit = self.shortRev or self.dirtyShortRev or "none";
      version =
        if commit != "none" && self ? lastModifiedDate then
          "0-unstable-${self.lastModifiedDate}"
        else
          "0-dev";
      mkPackage =
        pkgs:
        pkgs.callPackage ./nix/package.nix {
          src = self;
          inherit version commit;
        };
    in
    {
      packages = forAllSystems (
        _system: pkgs: rec {
          amnezigo = mkPackage pkgs;
          default = amnezigo;
        }
      );

      checks = forAllSystems (
        system: _pkgs: {
          default = self.packages.${system}.default;
        }
      );

      apps = forAllSystems (
        system: _pkgs: rec {
          amnezigo = {
            type = "app";
            program = "${self.packages.${system}.amnezigo}/bin/amnezigo";
            meta.description = "Run the amnezigo CLI";
          };
          default = amnezigo;
        }
      );

      overlays.default = final: _: {
        amnezigo = mkPackage final;
      };

      devShells = forAllSystems (
        _system: pkgs: {
          default = pkgs.mkShell {
            packages = [
              pkgs.go
              pkgs.golangci-lint
              pkgs.goreleaser
            ];
          };
        }
      );

      formatter = forAllSystems (_system: pkgs: pkgs.nixfmt-tree);
    };
}
