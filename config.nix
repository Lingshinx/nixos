let
  inherit (import utils/fs.nix) mapName list;
in
  {
    self,
    nixpkgs,
    colmena,
    ...
  } @ inputs: let
    outputs = (import ./flake.in.nix).outputs inputs;
    inherit (nixpkgs.lib) genAttrs;
    myLib = {
      paths = import utils/paths.nix;
      fs = import utils/fs.nix;
    };
    overlayMap = import ./overlays;
    overlays =
      overlayMap
      // {
        default = nixpkgs.lib.composeManyExtensions (builtins.attrValues overlayMap);
      };
    supportedSystems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    forEachSystem = f:
      genAttrs supportedSystems (
        system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [overlays.default];
            }
          )
      );
  in {
    devShells = forEachSystem (import ./dev-shell);
    overlays = overlays;
    legacyPackages = forEachSystem (pkgs: pkgs);
    formatter = forEachSystem (pkgs: pkgs.alejandra);
    nixosConfigurations =
      nixpkgs.lib.filterAttrs (_: v: v.class == "nixos") self.colmenaHive.nodes;
    colmenaHive = colmena.lib.makeHive ({
        meta = {
          specialArgs = {inherit inputs myLib;};
          nixpkgs = import nixpkgs {
            system = "x86_64-linux";
            overlays = [overlays.default];
          };
        };
        defaults = {
          imports = [./modules] ++ outputs.nixosModules;
          nixpkgs.overlays = [overlays.default] ++ outputs.overlays;
          system.stateVersion = "26.11";
        };
      }
      // (list.dirs ./hosts
        |> mapName (
          host: dir: {lib, ...}: {
            imports = [dir];
            networking.hostName = host;
            deployment.targetHost = lib.mkDefault host;
          }
        )));
  }
