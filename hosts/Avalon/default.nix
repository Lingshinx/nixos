host: {
  imports = [
    ../../system
    ./hardware
    ./keyring.nix
    (import ../template.nix ./home)
  ];

  system.stateVersion = "26.05";
  networking.hostName = host;
  features = {
    kde.enable = true;
    agents.fatima.enable = true;
    agents.fatima.ministers = [ "lingshin" ];
    nixpkgs.enable = true;
  };
  programs.steam.enable = true;
  programs.dux-shell.enable = true;
  programs.dux-shell.systemd.enable = false;
  programs.nix-ld.enable = true;
}
