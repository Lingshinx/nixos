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
      lix,
      home-manager,
      disko,
      silentSDDM,
      plymouth-theme-lagtrain,
      ...
    }:
    {
      modules = [
        disko.nixosModules.disko
        home-manager.nixosModules.home-manager
        silentSDDM.nixosModules.default
        lix.nixosModules.default
      ];
      overlays = [
        plymouth-theme-lagtrain.overlays.default
      ];
    };
}
