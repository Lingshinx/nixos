let
  inherit (import utils/fs.nix) mapName list;
in
  {nixpkgs, ...} @ inputs: let
    outputs = (import ./flake.in.nix).outputs inputs;
    inherit (nixpkgs.lib) genAttrs nixosSystem;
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
    nixosConfigurations =
      list.dirs ./hosts
      |> mapName (
        host: dir:
          nixosSystem {
            specialArgs = {
              inherit inputs myLib;
              hostname = host;
            };
            modules =
              [
                dir
                ./modules
                {
                  nixpkgs.overlays =
                    [
                      overlays.default
                    ]
                    ++ outputs.overlays;
                  networking.hostName = host;
                  system.stateVersion = "26.05";
                }
              ]
              ++ outputs.nixosModules;
          }
      );
    devShells = forEachSystem (import ./dev-shell);
    overlays = overlays;
    legacyPackages = forEachSystem (pkgs: pkgs);
    formatter = forEachSystem (pkgs: pkgs.alejandra);
  }
