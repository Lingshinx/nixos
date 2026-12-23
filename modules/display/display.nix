{
  config,
  lib,
  ...
}:
lib.mkIf (!config.features.isHeadless) {
  qt.enable = true;
  services.displayManager = {
    sddm = {
      enable = true;
      wayland.enable = true;
      theme = "silent";
      settings.General.DisplayServer = "wayland";
    };
  };
}
