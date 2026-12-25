{
  inputs = {
    colmena = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/colmena";
    };
    disko = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/disko";
    };
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager";
    };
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
    sops-nix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:Mic92/sops-nix";
    };
  };
  outputs = inputs: import ./config.nix inputs;
}
