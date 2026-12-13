let
  inherit (import utils/fs.nix) mapName list;
in
{
  inputs = with (import utils/fetch.nix); {
    nixpkgs = fetchGithub "NixOS/nixpkgs/nixos-unstable";
    home-manager = fetchFlake "nix-community/home-manager";
    silentSDDM = fetchFlake "lingshinx/SilentSDDM";
    plymouth-theme-lagtrain = fetchFlake "lingshinx/plymouth-theme-lagtrain";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      silentSDDM,
      plymouth-theme-lagtrain,
      ...
    }@inputs:
    let
      inherit (nixpkgs.lib) genAttrs nixosSystem;
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSystem = f: genAttrs supportedSystems (system: f (import nixpkgs { inherit system; }));
      myLib = {
        paths = import utils/paths.nix;
        fs = import utils/fs.nix;
      };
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
              home-manager.nixosModules.home-manager
              silentSDDM.nixosModules.default
              ./modules
              {
                nixpkgs.overlays = [
                  plymouth-theme-lagtrain.overlays.default
                ];
                networking.hostName = host;
              }
            ];
          }
        );
      devShells = forEachSystem (import ./dev-shell);
      legacyPackages = forEachSystem (pkgs: pkgs);
    };
}
