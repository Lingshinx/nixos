let
  inherit (import utils/fs.nix) list basename;
  hosts = basename (list.dirs ./hosts);
in
{
  inputs = with (import utils/fetch.nix); {
    nixpkgs = fetchGithub "NixOS/nixpkgs/nixos-unstable";
    home-manager = fetchFlake "nix-community/home-manager";
    silentSDDM = fetchFlake "lingshinx/SilentSDDM";
    plymouth-theme-lagtrain = fetchFlake "lingshinx/plymouth-theme-lagtrain";
  };

  outputs =
    { nixpkgs, ... }@inputs:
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
      nixosConfigurations = genAttrs hosts (
        host:
        nixosSystem {
          specialArgs = {
            inherit inputs myLib;
            hostname = host;
          };
          modules = [
            (import ./hosts/${host} host)
            ./modules
          ];
        }
      );
      devShells = forEachSystem (import ./dev-shell);
      legacyPackages = forEachSystem (pkgs: pkgs);
    };
}
