host: {
  imports = [
    ../../system
    ./hardware
    (import ../template.nix ./home)
  ];
  system.stateVersion = "26.05";
  networking.hostName = host;
  features = {
    kde.enable = true;
    waydroid.enable = true;
  };
  programs.steam.enable = true;
  programs.dux-shell.enable = true;
}
