{
  inputs = with (import utils/fetch.nix); {
    nixpkgs = fetchGithub "NixOS/nixpkgs/nixos-unstable";
    home-manager = fetchFlake "nix-community/home-manager";
    disko = fetchFlake "nix-community/disko";
    silentSDDM = fetchFlake "lingshinx/SilentSDDM";
    plymouth-theme-lagtrain = fetchFlake "lingshinx/plymouth-theme-lagtrain";
    nix-index-database = fetchFlake "nix-community/nix-index-database";
    sops-nix = fetchFlake "Mic92/sops-nix";
    colmena = fetchFlake "nix-community/colmena";
  };

  outputs = {
    home-manager,
    disko,
    silentSDDM,
    plymouth-theme-lagtrain,
    sops-nix,
    nix-index-database,
    ...
  }: {
    nixosModules = [
      disko.nixosModules.disko
      home-manager.nixosModules.home-manager
      silentSDDM.nixosModules.default
      sops-nix.nixosModules.sops
    ];
    homeModules = [
      nix-index-database.homeModules.default
    ];
    overlays = [
      nix-index-database.overlays.nix-index
      plymouth-theme-lagtrain.overlays.default
    ];
  };
}
