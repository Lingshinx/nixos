{
  imports = [
    ../../system/headless
    ./hardware
  ];

  features = {
    agents.fatima.enable = true;
    agents.fatima.ministers = [ "lingshin" ];
    nixpkgs.enable = true;
  };
  services.forgejo.enable = true;
  programs.nix-ld.enable = true;
}
