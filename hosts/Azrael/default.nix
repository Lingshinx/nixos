{
  imports = [
    ../../system
    ./hardware
    (import ../template.nix ./home)
  ];
  features = {
    kde.enable = true;
    waydroid.enable = true;
  };
  programs.steam.enable = true;
  programs.dux-shell.enable = true;
  services.hardware.bolt.enable = true;
}
