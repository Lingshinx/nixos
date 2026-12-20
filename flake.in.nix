let
  inherit (import utils/fs.nix) mapName list;
in
{
  inputs = with (import utils/fetch.nix); {
    nixpkgs = fetchGithub "NixOS/nixpkgs/nixos-unstable";
    home-manager = fetchFlake "nix-community/home-manager";
    disko = fetchFlake "nix-community/disko";
    silentSDDM = fetchFlake "lingshinx/SilentSDDM";
    plymouth-theme-lagtrain = fetchFlake "lingshinx/plymouth-theme-lagtrain";
    lix.url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
  };

  outputs =
    {
      nixpkgs,
      lix,
      home-manager,
      disko,
      silentSDDM,
      plymouth-theme-lagtrain,
      ...
    }@inputs:
    let
      inherit (nixpkgs.lib) genAttrs nixosSystem;
      myLib = {
        paths = import utils/paths.nix;
        fs = import utils/fs.nix;
      };
      overlayMap = import ./overlays;
      overlays = overlayMap // {
        default = nixpkgs.lib.composeManyExtensions (builtins.attrValues overlayMap);
      };
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSystem =
        f:
        genAttrs supportedSystems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ overlays.default ];
            }
          )
        );
    in
    {
      nixosConfigurations =
        list.dirs ./hosts
        |> mapName (
          host: dir:
          nixosSystem {
            specialArgs = {
              inherit inputs myLib;
              hostname = host;
            };
            modules = [
              dir
              disko.nixosModules.disko
              home-manager.nixosModules.home-manager
              silentSDDM.nixosModules.default
              lix.nixosModules.default
              ./modules
              {
                nixpkgs.overlays = [
                  overlays.default
                  plymouth-theme-lagtrain.overlays.default
                ];
                networking.hostName = host;
                system.stateVersion = "26.05";
              }
            ];
          }
        );
      devShells = forEachSystem (import ./dev-shell);
      overlays = overlays;
      legacyPackages = forEachSystem (pkgs: pkgs);
    };
}
