{
  pkgs,
  inputs,
  ...
}:
{
  imports = [ inputs.silentSDDM.nixosModules.default ];

  qt.enable = true;
  services.displayManager = {
    defaultSession = "niri";
    sddm = {
      enable = true;
      wayland.enable = true;
      theme = "silent";
      settings.General.DisplayServer = "wayland";
    };
  };
  programs.niri.enable = true;
  environment.systemPackages = [ pkgs.xwayland-satellite ];
}
