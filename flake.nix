{
  inputs = {
    disko = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/disko";
    };
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager";
    };
    lix.url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
    nix-index-database = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/nix-index-database";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    plymouth-theme-lagtrain = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:lingshinx/plymouth-theme-lagtrain";
    };
    silentSDDM = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:lingshinx/SilentSDDM";
    };
  };
  outputs = inputs: import ./config.nix inputs;
}